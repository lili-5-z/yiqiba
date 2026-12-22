package cn.yiqiba.util;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * HTML 无损空白压缩：把模板缩进、换行、连续空白折叠为单个空格，
 * 视觉渲染结果不变（浏览器本来就折叠 HTML 空白），但原始响应体积可减少约一半。
 * pre / textarea / script / style 的内容原样保留，避免破坏代码与预格式文本。
 */
public final class HtmlMinifier {

    private static final Pattern PROTECTED = Pattern.compile(
            "(?is)<(pre|textarea|script|style)\\b[^>]*>.*?</\\1\\s*>");
    private static final Pattern WHITESPACE = Pattern.compile("\\s+");

    private HtmlMinifier() {
    }

    public static String minify(String html) {
        if (html == null || html.isEmpty()) {
            return "";
        }
        Matcher matcher = PROTECTED.matcher(html);
        StringBuilder out = new StringBuilder(html.length());
        int last = 0;
        while (matcher.find()) {
            if (matcher.start() > last) {
                out.append(collapse(html.substring(last, matcher.start())));
            }
            out.append(matcher.group());
            last = matcher.end();
        }
        if (last < html.length()) {
            out.append(collapse(html.substring(last)));
        }
        return out.toString().trim();
    }

    private static String collapse(String segment) {
        if (segment.isEmpty()) {
            return segment;
        }
        return WHITESPACE.matcher(segment).replaceAll(" ");
    }
}
