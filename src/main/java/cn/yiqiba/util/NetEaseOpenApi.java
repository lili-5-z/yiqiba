package cn.yiqiba.util;

import com.alibaba.fastjson2.JSON;
import com.alibaba.fastjson2.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.Signature;
import java.security.spec.PKCS8EncodedKeySpec;
import java.util.Base64;
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 网易云音乐官方 OpenAPI 接入（仅服务端使用）。
 *
 * <p>凭证与令牌一律从 JVM 系统属性或环境变量读取，不写入源码、配置、数据库或日志。</p>
 * <ul>
 *   <li>AppID：{@code yiqiba.netease.appId} / {@code YIQIBA_NETEASE_APP_ID}</li>
 *   <li>PrivateKey（PKCS8 DER 的 Base64）：{@code yiqiba.netease.privateKey} / {@code YIQIBA_NETEASE_PRIVATE_KEY}</li>
 *   <li>实名 accessToken（可选）：{@code yiqiba.netease.accessToken} / {@code YIQIBA_NETEASE_ACCESS_TOKEN}</li>
 *   <li>设备 ID（可选）：{@code yiqiba.netease.deviceId} / {@code YIQIBA_NETEASE_DEVICE_ID}</li>
 * </ul>
 *
 * <p>授权方式：页面扫码登录拿到实名 accessToken 后由 {@link #setUserToken(String, long)} 注入内存，
 * 供「获取播放地址」接口使用；重启进程需重新授权。匿名令牌仅用于换取二维码，拿不到播放直链。</p>
 */
public final class NetEaseOpenApi {

    private static final String HOST = "https://openncm.music.163.com";
    private static final String PATH_ANON_LOGIN = "/openapi/music/basic/oauth2/login/anonymous";
    private static final String PATH_QRCODE = "/openapi/music/basic/user/oauth2/qrcodekey/get/v2";
    private static final String PATH_QR_POLL = "/openapi/music/basic/oauth2/device/login/qrcode/get";
    private static final String PATH_PLAY_URL = "/openapi/music/basic/song/playurl/get/v2";
    private static final int CONNECT_TIMEOUT = 5000;
    private static final int READ_TIMEOUT = 10000;

    private static final Pattern SONG_ID = Pattern.compile(
            "(?i)music\\.163\\.com[^\\s]*?(?:[?&]id=|/song/)(\\d+)");

    // 凭证：环境变量/系统属性给初始值，管理员可在运行时注入（仅内存）
    private static volatile String appId = firstNonBlank(
            System.getProperty("yiqiba.netease.appId"), System.getenv("YIQIBA_NETEASE_APP_ID"));
    private static volatile String privateKeyB64 = firstNonBlank(
            System.getProperty("yiqiba.netease.privateKey"), System.getenv("YIQIBA_NETEASE_PRIVATE_KEY"));
    private static volatile String deviceId = firstNonBlank(
            System.getProperty("yiqiba.netease.deviceId"), System.getenv("YIQIBA_NETEASE_DEVICE_ID"));
    /** 设备公网 IP：官方公共参数必填，缺失会以 2511「缺少clientIp参数」拒绝。 */
    private static volatile String clientIp = firstNonBlank(
            System.getProperty("yiqiba.netease.clientIp"), System.getenv("YIQIBA_NETEASE_CLIENT_IP"));
    private static volatile String userToken = firstNonBlank(
            System.getProperty("yiqiba.netease.accessToken"), System.getenv("YIQIBA_NETEASE_ACCESS_TOKEN"));
    private static volatile long userTokenExpire;

    /** 匿名令牌短缓存，避免每次取二维码都重新登录。 */
    private static volatile String cachedAnonToken;
    private static volatile long cachedAnonExpire;

    /** 二维码会话：key -> 过期毫秒（仅内存，防止用过期的 uniKey 轮询）。 */
    private static final Map<String, Long> QR_SESSIONS = new ConcurrentHashMap<>();

    private NetEaseOpenApi() {
    }

    /** 是否已配置可用于签名的凭证。 */
    public static boolean configured() {
        return appId != null && privateKeyB64 != null;
    }

    /** 是否已持有实名令牌。 */
    public static boolean hasUserToken() {
        return userToken != null && (userTokenExpire == 0 || userTokenExpire > System.currentTimeMillis());
    }

    /** 诊断状态：只返回布尔开关，绝不返回任何密钥/令牌本身。 */
    public static Map<String, Object> status() {
        Map<String, Object> m = new TreeMap<>();
        m.put("configured", configured());
        m.put("userToken", hasUserToken());
        return m;
    }

    /** 运行时配置凭证（管理员操作，仅内存生效）。 */
    public static void configure(String newAppId, String newPrivateKeyB64) throws NetEaseException {
        String a = newAppId == null ? "" : newAppId.trim();
        String k = newPrivateKeyB64 == null ? "" : newPrivateKeyB64.replaceAll("\\s", "");
        if (a.isEmpty() || k.isEmpty()) {
            throw new NetEaseException("AppID 与 PrivateKey 都不能为空");
        }
        // 先验签确保私钥可用，再写入，避免配了坏 key 把状态搞乱
        try {
            KeyFactory.getInstance("RSA").generatePrivate(new PKCS8EncodedKeySpec(Base64.getDecoder().decode(k)));
        } catch (Exception e) {
            throw new NetEaseException("PrivateKey 格式不正确（需 PKCS8 DER 的 Base64）");
        }
        appId = a;
        privateKeyB64 = k;
        cachedAnonToken = null;
        cachedAnonExpire = 0;
    }

    /** 注入实名令牌（扫码成功后调用）。 */
    public static void setUserToken(String token, long expireTime) {
        userToken = token == null || token.trim().isEmpty() ? null : token.trim();
        userTokenExpire = normalizeExpire(expireTime);
    }

    /**
     * 官方 expireTime 在不同接口中可能表示：毫秒时间戳、秒时间戳或有效秒数。
     * 统一换算成毫秒时间戳，避免刚授权就被判定过期。
     */
    private static long normalizeExpire(long value) {
        if (value <= 0) {
            return 0L;
        }
        long now = System.currentTimeMillis();
        if (value >= 100_000_000_000L) {
            return value;
        }
        if (value >= 1_000_000_000L) {
            return value * 1000L;
        }
        return now + value * 1000L;
    }

    /** 从网易云歌曲链接提取数字歌曲 ID。 */
    public static String songId(String ref) {
        if (ref == null) {
            return null;
        }
        Matcher matcher = SONG_ID.matcher(ref.trim());
        return matcher.find() ? matcher.group(1) : null;
    }

    /** 创建扫码登录会话，返回二维码链接与 uniKey。 */
    public static QrSession createQrSession() throws NetEaseException {
        if (!configured()) {
            throw new NetEaseException("请先在页面配置网易云 AppID 与 PrivateKey");
        }
        String token = anonymousToken();
        String biz = new JSONObject().fluentPut("type", 2)
                .fluentPut("expiredKey", "300").toJSONString();
        JSONObject resp = post(PATH_QRCODE, biz, token);
        int code = resp.getIntValue("code", -1);
        JSONObject data = resp.getJSONObject("data");
        if (code != 200 || data == null) {
            throw new NetEaseException("获取二维码失败（code=" + code + "：" + safeMsg(resp.getString("msg")) + "）");
        }
        String key = firstNonBlank(data.getString("uniKey"), data.getString("key"));
        String url = firstNonBlank(data.getString("qrCodeUrl"), data.getString("qrcodeUrl"));
        long expire = normalizeExpire(data.getLongValue("expireTime", 0L));
        if (key == null || url == null) {
            throw new NetEaseException("二维码返回缺少 key 或链接");
        }
        long validUntil = expire > System.currentTimeMillis()
                ? expire : System.currentTimeMillis() + 5 * 60_000L;
        QR_SESSIONS.put(key, validUntil);
        QrSession s = new QrSession();
        s.key = key;
        s.qrCodeUrl = url;
        s.expireAt = validUntil;
        return s;
    }

    /**
     * 轮询扫码状态：WAITING / EXPIRED / SUCCESS / ERROR；SUCCESS 时 token 已自动注入内存。
     */
    public static QrPoll poll(String key) throws NetEaseException {
        if (key == null || key.trim().isEmpty()) {
            throw new NetEaseException("二维码会话无效");
        }
        Long expire = QR_SESSIONS.get(key);
        if (expire == null || expire < System.currentTimeMillis()) {
            QrPoll p = new QrPoll();
            p.status = "EXPIRED";
            return p;
        }
        if (!configured()) {
            throw new NetEaseException("网易云凭证未配置");
        }
        String token = anonymousToken();
        String biz = new JSONObject().fluentPut("key", key)
                .fluentPut("clientId", appId).toJSONString();
        JSONObject resp = post(PATH_QR_POLL, biz, token);
        int code = resp.getIntValue("code", -1);
        if (code != 200) {
            QrPoll p = new QrPoll();
            p.status = "ERROR";
            p.message = "轮询失败（code=" + code + "）";
            return p;
        }
        JSONObject data = resp.getJSONObject("data");
        int status = data == null ? 0 : data.getIntValue("status", 0);
        QrPoll p = new QrPoll();
        if (status == 803) {
            JSONObject at = data.getJSONObject("accessToken");
            String accessToken = at == null ? null : firstNonBlank(
                    at.getString("accessToken"), at.getString("token"));
            long expireTime = at == null ? 0 : at.getLongValue("expireTime", 0);
            if (accessToken != null) {
                setUserToken(accessToken, expireTime);
                QR_SESSIONS.remove(key);
                p.status = "SUCCESS";
                p.message = "授权成功，现在可以在项目内同步听歌了";
            } else {
                p.status = "ERROR";
                p.message = "授权返回缺少令牌";
            }
        } else if (status == 800) {
            // 800 = 二维码已过期
            p.status = "EXPIRED";
            p.message = "二维码已过期，请重新获取";
            QR_SESSIONS.remove(key);
        } else if (status == 802) {
            // 802 = 已扫码，等待手机端确认
            p.status = "WAITING";
            p.message = "已扫码，请在手机上点「确认登录」";
        } else {
            p.status = "WAITING";
            p.message = "等待扫码…";
        }
        return p;
    }

    /**
     * 解析歌曲播放直链。优先用实名 token；否则用匿名 token 尽力尝试。
     * 任何失败都抛出 {@link NetEaseException}，由调用方决定降级策略。
     */
    public static PlayUrl resolve(String songId) throws NetEaseException {
        if (!configured()) {
            throw new NetEaseException("网易云接口未配置凭证");
        }
        if (songId == null || !songId.matches("\\d+")) {
            throw new NetEaseException("不是有效的网易云歌曲 ID");
        }
        String token = hasUserToken() ? userToken : anonymousToken();
        if (token == null) {
            throw new NetEaseException("未取得可用的网易云登录令牌");
        }

        String biz = new JSONObject().fluentPut("songId", Long.parseLong(songId))
                .fluentPut("bitrate", 999000).toJSONString();
        JSONObject resp = post(PATH_PLAY_URL, biz, token);
        int code = resp.getIntValue("code", -1);
        if (code == 300) {
            // 官方限制：个人开发者账号只能使用 ncm-cli，不开放播放地址等 OpenAPI
            throw new NetEaseException("网易云个人开发者不支持播放地址 API（官方仅提供 ncm-cli），请改用「上传本地音频」同步");
        }
        if (code != 200) {
            throw new NetEaseException("网易云接口返回 " + code + "：" + safeMsg(resp.getString("msg")));
        }
        JSONObject data = resp.getJSONObject("data");
        if (data == null) {
            throw new NetEaseException("网易云未返回播放信息");
        }
        int subCode = data.getIntValue("subCode", 0);
        String url = data.getString("url");
        if (subCode != 0 || url == null || url.trim().isEmpty()) {
            throw new NetEaseException("该歌曲当前不可播放"
                    + (subCode != 0 ? "（限制码 " + subCode + "）" : "（无播放地址）"));
        }
        PlayUrl result = new PlayUrl();
        result.url = url.trim();
        result.bitrate = data.getIntValue("br", 0);
        result.level = data.getString("level");
        result.freeTrial = data.getBooleanValue("freeTrial");
        return result;
    }

    /** 匿名登录：用 AppID + 私钥签名换匿名令牌，短缓存。 */
    private static String anonymousToken() throws NetEaseException {
        String cached = cachedAnonToken;
        if (cached != null && cachedAnonExpire > System.currentTimeMillis()) {
            return cached;
        }
        String biz = new JSONObject().fluentPut("clientId", appId).toJSONString();
        JSONObject resp = post(PATH_ANON_LOGIN, biz, null);
        int code = resp.getIntValue("code", -1);
        JSONObject data = resp.getJSONObject("data");
        if (code != 200 || data == null) {
            throw new NetEaseException("网易云匿名登录失败（code=" + code + "：" + safeMsg(resp.getString("msg")) + "）");
        }
        String token = firstNonBlank(data.getString("accessToken"), data.getString("token"));
        if (token == null) {
            throw new NetEaseException("网易云匿名登录未返回令牌");
        }
        long expire = normalizeExpire(data.getLongValue("expireTime", 0L));
        long validUntil = expire > System.currentTimeMillis()
                ? expire - 60_000L : System.currentTimeMillis() + 30 * 60_000L;
        cachedAnonToken = token;
        cachedAnonExpire = validUntil;
        return token;
    }

    /** 统一 POST：拼公共参数 → 签名 → 请求 → 解析 envelope。 */
    private static JSONObject post(String path, String bizContent, String accessToken) throws NetEaseException {
        String timestamp = String.valueOf(System.currentTimeMillis());
        String device = deviceJson();

        Map<String, String> params = new TreeMap<>();
        params.put("appId", appId);
        params.put("bizContent", bizContent);
        params.put("device", device);
        params.put("signType", "RSA_SHA256");
        params.put("timestamp", timestamp);
        // accessToken 参与公共参数签名（与官方 CLI 行为一致）
        if (accessToken != null) {
            params.put("accessToken", accessToken);
        }
        params.put("sign", sign(params));

        JSONObject body = new JSONObject();
        for (Map.Entry<String, String> e : params.entrySet()) {
            body.put(e.getKey(), e.getValue());
        }

        HttpURLConnection conn = null;
        try {
            URL url = new URL(HOST + path);
            conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setConnectTimeout(CONNECT_TIMEOUT);
            conn.setReadTimeout(READ_TIMEOUT);
            conn.setDoOutput(true);
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setRequestProperty("User-Agent", "ncm-0.1.7");
            conn.setRequestProperty("Referer", "https://music.163.com/");
            byte[] payload = body.toJSONString().getBytes(StandardCharsets.UTF_8);
            conn.setFixedLengthStreamingMode(payload.length);
            try (OutputStream os = conn.getOutputStream()) {
                os.write(payload);
            }
            int status = conn.getResponseCode();
            InputStream in = status >= 200 && status < 300 ? conn.getInputStream() : conn.getErrorStream();
            String text = readAll(in);
            if (text == null || text.trim().isEmpty()) {
                throw new NetEaseException("网易云接口无响应（HTTP " + status + "）");
            }
            return JSON.parseObject(text);
        } catch (NetEaseException e) {
            throw e;
        } catch (Exception e) {
            throw new NetEaseException("请求网易云接口失败：" + e.getClass().getSimpleName());
        } finally {
            if (conn != null) {
                conn.disconnect();
            }
        }
    }

    /**
     * 签名串 = 按 key 排序后的 {@code k=v&...}（值不 URL 编码），RSA-SHA256 + Base64。
     * 该规则已用官方 CLI 抓包签名复现验证一致。
     */
    static String sign(Map<String, String> params) throws NetEaseException {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : new TreeMap<>(params).entrySet()) {
            if (sb.length() > 0) {
                sb.append('&');
            }
            sb.append(e.getKey()).append('=').append(e.getValue());
        }
        try {
            byte[] der = Base64.getDecoder().decode(privateKeyB64.replaceAll("\\s", ""));
            PrivateKey key = KeyFactory.getInstance("RSA").generatePrivate(new PKCS8EncodedKeySpec(der));
            Signature signature = Signature.getInstance("SHA256withRSA");
            signature.initSign(key);
            signature.update(sb.toString().getBytes(StandardCharsets.UTF_8));
            return Base64.getEncoder().encodeToString(signature.sign());
        } catch (Exception e) {
            throw new NetEaseException("网易云签名失败：私钥配置无效");
        }
    }

    /** 设备指纹，结构与官方 CLI 抓包一致（clientIp 缺失会被服务端以 2511 拒绝）。 */
    private static String deviceJson() {
        String dId = deviceId != null ? deviceId : defaultDeviceId();
        JSONObject d = new JSONObject();
        d.put("deviceType", "openapi");
        d.put("os", "ncmcli");
        d.put("appVer", "0.1.7");
        d.put("channel", "ncmcli");
        d.put("model", "Windows_x64_cli");
        d.put("brand", "ncmcli");
        d.put("osVer", "10.0.26300");
        d.put("clientIp", clientIp != null ? clientIp : "183.6.81.6");
        d.put("deviceId", dId);
        return d.toJSONString();
    }

    private static String defaultDeviceId() {
        String base = System.getProperty("user.name", "user") + "|" + System.getProperty("os.name", "os");
        return "yqb_" + Integer.toUnsignedString(base.hashCode());
    }

    private static String readAll(InputStream in) throws Exception {
        if (in == null) {
            return null;
        }
        try (ByteArrayOutputStream bos = new ByteArrayOutputStream()) {
            byte[] buf = new byte[4096];
            int n;
            while ((n = in.read(buf)) != -1) {
                bos.write(buf, 0, n);
            }
            return new String(bos.toByteArray(), StandardCharsets.UTF_8);
        }
    }

    private static String firstNonBlank(String a, String b) {
        if (a != null && !a.trim().isEmpty()) return a.trim();
        if (b != null && !b.trim().isEmpty()) return b.trim();
        return null;
    }

    private static String safeMsg(String msg) {
        if (msg == null) return "接口拒绝";
        String m = msg.trim();
        return m.length() > 40 ? m.substring(0, 40) : m;
    }

    /** 播放地址解析结果。 */
    public static final class PlayUrl {
        public String url;
        public int bitrate;
        public String level;
        public boolean freeTrial;
    }

    /** 二维码会话。 */
    public static final class QrSession {
        public String key;
        public String qrCodeUrl;
        public long expireAt;
    }

    /** 扫码轮询结果。 */
    public static final class QrPoll {
        public String status;   // WAITING / EXPIRED / SUCCESS / ERROR
        public String message;
    }

    /** 网易云接口业务异常（消息均已脱敏）。 */
    public static final class NetEaseException extends Exception {
        public NetEaseException(String message) {
            super(message);
        }
    }
}
