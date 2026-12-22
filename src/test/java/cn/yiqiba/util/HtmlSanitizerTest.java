package cn.yiqiba.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class HtmlSanitizerTest {

    @Test
    void cleanReturnsEmptyForNullAndBlank() {
        assertEquals("", HtmlSanitizer.clean(null));
        assertEquals("", HtmlSanitizer.clean("   "));
    }

    @Test
    void cleanKeepsWhitelistedTagsAndStripsUnknownOnes() {
        assertEquals("<p>你好<strong>世界</strong></p>", HtmlSanitizer.clean("<p>你好<strong>世界</strong></p>"));
        assertEquals("段落", HtmlSanitizer.clean("<section>段落</section>"));
        assertEquals("<h2>标题</h2><ul><li>一</li></ul>", HtmlSanitizer.clean("<h2>标题</h2><ul><li>一</li></ul>"));
    }

    @Test
    void cleanStripsEventHandlersAndDangerousUrls() {
        assertEquals("<p>点击</p>", HtmlSanitizer.clean("<p onclick=\"alert(1)\" style=\"color:red\">点击</p>"));
        assertEquals("<a>恶意链接</a>", HtmlSanitizer.clean("<a href=\"javascript:alert(1)\">恶意链接</a>"));
        assertEquals("<a>空链接</a>", HtmlSanitizer.clean("<a>空链接</a>"));
        assertEquals("", HtmlSanitizer.clean("<img src=\"x\" onerror=\"alert(1)\">"));
    }

    @Test
    void cleanKeepsSafeLinksAndImages() {
        assertEquals("<a href=\"https://example.com/a?b=1\" rel=\"nofollow noopener\" target=\"_blank\">站外</a>",
                HtmlSanitizer.clean("<a href=\"https://example.com/a?b=1\" target=\"_self\">站外</a>"));
        assertEquals("<a href=\"/space/1\" rel=\"nofollow noopener\" target=\"_blank\">站内</a>",
                HtmlSanitizer.clean("<a href='/space/1'>站内</a>"));
        assertEquals("<a href=\"mailto:hi@example.com\" rel=\"nofollow noopener\" target=\"_blank\">邮箱</a>",
                HtmlSanitizer.clean("<a href=\"mailto:hi@example.com\">邮箱</a>"));
        assertEquals("<img src=\"/static/uploads/space/a.png\" alt=\"图片\">",
                HtmlSanitizer.clean("<img src=\"/static/uploads/space/a.png\" alt=\"图片\" onerror=\"x\">"));
        assertEquals("<img src=\"https://example.com/a.png\">",
                HtmlSanitizer.clean("<img src=\"https://example.com/a.png\">"));
    }

    @Test
    void cleanRemovesScriptStyleBlocksAndComments() {
        assertEquals("安全文本", HtmlSanitizer.clean("<script>alert(1)</script>安全文本"));
        assertEquals("样式", HtmlSanitizer.clean("<style>body{display:none}</style>样式"));
        assertEquals("前后", HtmlSanitizer.clean("前<!-- 注释 -->后"));
        assertEquals("内容", HtmlSanitizer.clean("<!-- 整段注释 -->内容"));
    }

    @Test
    void cleanNormalizesBrAndEscapesStrayAngleBracket() {
        assertEquals("<p>第一行</p><br><p>第二行</p>", HtmlSanitizer.clean("<p>第一行</p><br><p>第二行</p>"));
        assertEquals("第一行<br>第二行", HtmlSanitizer.clean("第一行<br/>第二行"));
        assertEquals("a &lt; b", HtmlSanitizer.clean("a < b"));
        assertEquals("", HtmlSanitizer.clean("</br>"));
    }

    @Test
    void cleanDecodesEntitiesInAttributesBeforeValidating() {
        // &#106;avascript: 应被解码后识别为危险协议而丢弃
        assertEquals("<a>链接</a>", HtmlSanitizer.clean("<a href=\"&#106;avascript:alert(1)\">链接</a>"));
        // &amp; 在合法 https 链接中保留为字面 &
        assertEquals("<a href=\"https://example.com/?a=1&amp;b=2\" rel=\"nofollow noopener\" target=\"_blank\">x</a>",
                HtmlSanitizer.clean("<a href=\"https://example.com/?a=1&amp;b=2\">x</a>"));
    }

    @Test
    void toPlainTextRemovesMarkupAndTurnsBlocksIntoNewlines() {
        assertEquals("第一行\n第二行\n续行",
                HtmlSanitizer.toPlainText("<p>第一行</p><p>第二行<br>续行</p>"));
        assertEquals("a b & c", HtmlSanitizer.toPlainText("<p>a&nbsp;b &amp; c</p>"));
        assertEquals("安全", HtmlSanitizer.toPlainText("<script>alert(1)</script>安全"));
        assertEquals("", HtmlSanitizer.toPlainText(null));
        assertEquals("", HtmlSanitizer.toPlainText(""));
        assertEquals("一\n\n二", HtmlSanitizer.toPlainText("一<br><br><br><br>二"));
    }

    @Test
    void toPlainTextDecodesNumericEntities() {
        assertEquals("A", HtmlSanitizer.toPlainText("&#65;"));
        assertEquals("B", HtmlSanitizer.toPlainText("&#x42;"));
    }

    @Test
    void isHtmlDetectsRichTextHints() {
        assertTrue(HtmlSanitizer.isHtml("<p>段落</p>"));
        assertTrue(HtmlSanitizer.isHtml("<STRONG>加粗</STRONG>"));
        assertTrue(HtmlSanitizer.isHtml("a<br>b"));
        assertFalse(HtmlSanitizer.isHtml("纯文本内容"));
        assertFalse(HtmlSanitizer.isHtml("a < 3 且 c > 2"));
        assertFalse(HtmlSanitizer.isHtml(null));
        assertFalse(HtmlSanitizer.isHtml("<span>不在提示列表</span>"));
    }

    @Test
    void escapeEscapesHtmlSpecialChars() {
        assertEquals("", HtmlSanitizer.escape(null));
        assertEquals("&lt;a&gt;&amp;&quot;&#39;&lt;/a&gt;", HtmlSanitizer.escape("<a>&\"'</a>"));
    }
}
