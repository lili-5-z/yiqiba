package cn.yiqiba.util;

import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONArray;
import com.alibaba.fastjson2.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.logging.Logger;

/**
 * 智谱 GLM 对话客户端（OpenAI 兼容接口）。
 * 只负责网络请求与响应解析；超时/异常由调用方捕获并降级。
 * 主模型（默认 glm-4.7-flash）限流或不可用时，自动切到免费备用模型。
 */
public final class ZhipuClient {

    private static final Logger LOG = Logger.getLogger(ZhipuClient.class.getName());
    /** 推理模型会先消耗思考 token，额度给足避免正文为空。 */
    private static final int MAX_TOKENS = 2048;

    private ZhipuClient() {
    }

    /** 调用失败时抛出，由 AssistantService 捕获降级。 */
    public static class ZhipuException extends Exception {
        private final int httpStatus;
        private final boolean fallbackable;

        public ZhipuException(String message) {
            this(message, 0, true, null);
        }

        public ZhipuException(String message, int httpStatus, boolean fallbackable) {
            this(message, httpStatus, fallbackable, null);
        }

        public ZhipuException(String message, int httpStatus, boolean fallbackable, Throwable cause) {
            super(message, cause);
            this.httpStatus = httpStatus;
            this.fallbackable = fallbackable;
        }

        public int getHttpStatus() {
            return httpStatus;
        }

        public boolean isFallbackable() {
            return fallbackable;
        }
    }

    /**
     * 单次对话。system 为硬性规则与数据上下文，user 为本次输入。
     * 主模型失败（限流/超时/5xx/空回复/网络异常）时自动尝试备用模型。
     */
    public static String chat(String system, String user, String historyJson) throws ZhipuException {
        if (!AiConfig.configured()) {
            throw new ZhipuException("AI 未配置", 0, false);
        }
        String primary = AiConfig.model();
        try {
            return callModel(primary, system, user, historyJson);
        } catch (ZhipuException e) {
            String fallback = AiConfig.fallbackModel();
            if (!e.isFallbackable() || fallback.isEmpty() || fallback.equals(primary)) {
                throw e;
            }
            LOG.warning("智谱模型 " + primary + " 调用失败，切换备用模型 " + fallback + "：" + e.getMessage());
            try {
                return callModel(fallback, system, user, historyJson);
            } catch (ZhipuException fe) {
                throw new ZhipuException(e.getMessage() + "；备用模型也失败：" + fe.getMessage(),
                        fe.getHttpStatus(), false, fe);
            }
        }
    }

    private static String callModel(String model, String system, String user, String historyJson) throws ZhipuException {
        HttpURLConnection conn = null;
        try {
            JSONObject body = new JSONObject();
            body.put("model", model);
            body.put("temperature", 0.45);
            body.put("max_tokens", MAX_TOKENS);

            JSONArray messages = new JSONArray();
            JSONObject sys = new JSONObject();
            sys.put("role", "system");
            sys.put("content", system);
            messages.add(sys);

            // 历史对话（最多 10 轮），由调用方已裁剪
            if (historyJson != null && !historyJson.trim().isEmpty()) {
                JSONArray history = JSON.parseArray(historyJson);
                if (history != null) {
                    for (int i = 0; i < history.size() && i < 20; i++) {
                        JSONObject item = history.getJSONObject(i);
                        if (item == null) {
                            continue;
                        }
                        JSONObject msg = new JSONObject();
                        msg.put("role", "user".equals(item.getString("role")) ? "user" : "assistant");
                        msg.put("content", safeSlice(item.getString("content"), 1000));
                        messages.add(msg);
                    }
                }
            }

            JSONObject question = new JSONObject();
            question.put("role", "user");
            question.put("content", safeSlice(user, 1000));
            messages.add(question);
            body.put("messages", messages);

            URL url = new URL(AiConfig.apiUrl());
            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setConnectTimeout(AiConfig.connectTimeout());
            conn.setReadTimeout(AiConfig.readTimeout());
            conn.setDoOutput(true);
            conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
            conn.setRequestProperty("Authorization", "Bearer " + AiConfig.apiKey());
            conn.setRequestProperty("Accept", "application/json");

            byte[] payload = body.toJSONString().getBytes(StandardCharsets.UTF_8);
            conn.setFixedLengthStreamingMode(payload.length);
            try (OutputStream os = conn.getOutputStream()) {
                os.write(payload);
                os.flush();
            }

            int status = conn.getResponseCode();
            InputStream stream = status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream();
            String response = readAll(stream);
            if (status < 200 || status >= 300) {
                boolean fallbackable = status == 429 || status >= 500;
                throw new ZhipuException("AI 服务返回 " + status + "：" + safeSlice(response, 120), status, fallbackable);
            }

            JSONObject json = JSON.parseObject(response);
            JSONArray choices = json == null ? null : json.getJSONArray("choices");
            if (choices == null || choices.isEmpty()) {
                throw new ZhipuException("AI 服务未返回内容", status, true);
            }
            JSONObject message = choices.getJSONObject(0).getJSONObject("message");
            String content = message == null ? null : message.getString("content");
            if (content == null || content.trim().isEmpty()) {
                throw new ZhipuException("AI 返回内容为空", status, true);
            }
            return content.trim();
        } catch (ZhipuException e) {
            throw e;
        } catch (Exception e) {
            // 网络/超时/解析异常均可尝试备用模型
            throw new ZhipuException("AI 服务暂不可用：" + e.getMessage(), 0, true, e);
        } finally {
            if (conn != null) {
                conn.disconnect();
            }
        }
    }

    private static String readAll(InputStream in) throws Exception {
        if (in == null) {
            return "";
        }
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buffer = new byte[4096];
        int n;
        try {
            while ((n = in.read(buffer)) != -1) {
                out.write(buffer, 0, n);
            }
        } finally {
            try {
                in.close();
            } catch (Exception ignored) {
                // ignore
            }
        }
        return new String(out.toByteArray(), StandardCharsets.UTF_8);
    }

    private static String safeSlice(String text, int max) {
        if (text == null) {
            return "";
        }
        return text.length() <= max ? text : text.substring(0, max);
    }
}
