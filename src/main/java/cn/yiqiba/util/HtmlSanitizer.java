package cn.yiqiba.util;

import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 富文本白名单净化：只保留基础排版标签，避免 XSS；同时提供纯文本提取。 */
public final class HtmlSanitizer {

    private static final Set<String> ALLOWED = new HashSet<>(Arrays.asList(
            "p", "div", "br", "strong", "b", "em", "i", "u", "h2", "h3",
            "ul", "ol", "li", "blockquote", "pre", "code", "a", "img", "span"));

    private static final Pattern TAG = Pattern.compile(
            "<\\s*(/?)\\s*([a-zA-Z][a-zA-Z0-9]*)((?:\\s+[^<>]*?)?)\\s*(/?)>");
    private static final Pattern ATTR = Pattern.compile(
            "([a-zA-Z_:][-a-zA-Z0-9_:.]*)\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)'|([^\\s\"'>]+))");
    private static final Pattern URL_OK = Pattern.compile(
            "^(https?://|/)[^\\s\"'<>]*$", Pattern.CASE_INSENSITIVE);
    private static final Pattern MAIL_OK = Pattern.compile(
            "^(mailto:)?[^\\s\"'<>@]+@[^\\s\"'<>@]+$", Pattern.CASE_INSENSITIVE);
    private static final Pattern BLOCK_BODY = Pattern.compile(
            "(?is)<\\s*(script|style|iframe|object|embed|title)\\b[^>]*>.*?<\\s*/\\s*\\1\\s*>");
    private static final Pattern COMMENT = Pattern.compile("(?s)<!--.*?-->");
    private static final Pattern PLAIN_TAG = Pattern.compile("<[^>]*>");
    private static final Pattern HTML_HINT = Pattern.compile(
            "(?i)<\\s*(p|div|br|strong|b|em|i|u|h2|h3|ul|ol|li|blockquote|pre|code|a|img)\\b");

    private HtmlSanitizer() {
    }

    /** 白名单净化，返回可直接输出的 HTML。 */
    public static String clean(String html) {
        if (html == null || html.trim().isEmpty()) {
            return "";
        }
        String source = COMMENT.matcher(html).replaceAll("");
        source = BLOCK_BODY.matcher(source).replaceAll("");
        StringBuilder out = new StringBuilder(source.length());
        Matcher m = TAG.matcher(source);
        int pos = 0;
        while (pos < source.length()) {
            m.region(pos, source.length());
            if (m.lookingAt()) {
                String name = m.group(2).toLowerCase(Locale.ROOT);
                if ("/".equals(m.group(1))) {
                    if (ALLOWED.contains(name) && !"br".equals(name)) {
                        out.append("</").append(name).append('>');
                    }
                } else if (ALLOWED.contains(name)) {
                    out.append(buildTag(name, m.group(3)));
                }
                pos = m.end();
            } else {
                char c = source.charAt(pos);
                if (c == '<') {
                    out.append("&lt;");
                } else {
                    out.append(c);
                }
                pos++;
            }
        }
        return out.toString();
    }

    private static String buildTag(String name, String attrText) {
        if ("br".equals(name)) {
            return "<br>";
        }
        String href = null;
        String src = null;
        String alt = null;
        Matcher am = ATTR.matcher(attrText == null ? "" : attrText);
        while (am.find()) {
            String key = am.group(1).toLowerCase(Locale.ROOT);
            String value = am.group(2) != null ? am.group(2)
                    : (am.group(3) != null ? am.group(3) : am.group(4));
            if (value == null) {
                continue;
            }
            value = unescape(value).trim();
            if ("href".equals(key) && (URL_OK.matcher(value).matches() || MAIL_OK.matcher(value).matches())) {
                href = value;
            } else if ("src".equals(key) && URL_OK.matcher(value).matches()) {
                src = value;
            } else if ("alt".equals(key)) {
                alt = value;
            }
        }
        if ("img".equals(name)) {
            if (src == null) {
                return "";
            }
            StringBuilder tag = new StringBuilder("<img src=\"").append(attrEscape(src)).append('"');
            if (alt != null && !alt.isEmpty()) {
                tag.append(" alt=\"").append(attrEscape(alt)).append('"');
            }
            return tag.append(">").toString();
        }
        if ("a".equals(name)) {
            if (href == null) {
                return "<a>";
            }
            return "<a href=\"" + attrEscape(href) + "\" rel=\"nofollow noopener\" target=\"_blank\">";
        }
        return "<" + name + ">";
    }

    /** 提取纯文本，用于长度校验与摘要。 */
    public static String toPlainText(String html) {
        if (html == null || html.isEmpty()) {
            return "";
        }
        String source = COMMENT.matcher(html).replaceAll("");
        source = BLOCK_BODY.matcher(source).replaceAll("");
        source = source.replaceAll("(?i)<\\s*br\\s*/?\\s*>", "\n");
        source = source.replaceAll("(?i)</\\s*(p|div|h2|h3|li|blockquote|pre)\\s*>", "\n");
        source = PLAIN_TAG.matcher(source).replaceAll("");
        source = unescape(source);
        source = source.replace('\u00a0', ' ');
        source = source.replaceAll("[ \\t]+\\n", "\n").replaceAll("\\n{3,}", "\n\n");
        return source.trim();
    }

    /** 是否看起来是富文本（含基础排版标签）。 */
    public static boolean isHtml(String text) {
        return text != null && HTML_HINT.matcher(text).find();
    }

    /** 纯文本转义，用于兼容旧的纯文本动态。 */
    public static String escape(String text) {
        if (text == null) {
            return "";
        }
        return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    private static String attrEscape(String value) {
        return escape(value);
    }

    private static String unescape(String text) {
        if (text == null || text.indexOf('&') < 0) {
            return text == null ? "" : text;
        }
        String s = text.replace("&nbsp;", "\u00a0").replace("&lt;", "<").replace("&gt;", ">")
                .replace("&quot;", "\"").replace("&#39;", "'").replace("&apos;", "'")
                .replace("&amp;", "&");
        Matcher m = Pattern.compile("&#(x?)([0-9a-fA-F]+);").matcher(s);
        StringBuffer sb = new StringBuffer();
        while (m.find()) {
            try {
                int code = Integer.parseInt(m.group(2), m.group(1).isEmpty() ? 10 : 16);
                m.appendReplacement(sb, Matcher.quoteReplacement(new String(Character.toChars(code))));
            } catch (Exception e) {
                m.appendReplacement(sb, Matcher.quoteReplacement(m.group()));
            }
        }
        m.appendTail(sb);
        return sb.toString();
    }
}
