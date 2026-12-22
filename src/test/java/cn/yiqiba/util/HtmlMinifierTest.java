package cn.yiqiba.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class HtmlMinifierTest {

    @Test
    void nullAndEmptyAreSafe() {
        assertEquals("", HtmlMinifier.minify(null));
        assertEquals("", HtmlMinifier.minify(""));
        assertEquals("", HtmlMinifier.minify("   \n\t  "));
    }

    @Test
    void collapsesTemplateIndentationAndWhitespace() {
        String html = "<div>\n    <p>你好，   世界</p>\n\n    <span> a </span>\n</div>";
        assertEquals("<div> <p>你好， 世界</p> <span> a </span> </div>", HtmlMinifier.minify(html));
    }

    @Test
    void preservesPreTextareaScriptAndStyleVerbatim() {
        String script = "<script>\n  var a = \"x    y\";\n  // 注释\n</script>";
        String style = "<style>\n  .a   .b { color: red; }\n</style>";
        String pre = "<pre>  第一行\n    第二行  </pre>";
        String textarea = "<textarea>  多空格   保留\n 换行 </textarea>";
        String html = "<div>\n   " + script + "\n   " + style + "\n   " + pre + "\n   " + textarea + "\n</div>";

        String minified = HtmlMinifier.minify(html);

        assertTrue(minified.contains(script), "script 内容必须原样保留");
        assertTrue(minified.contains(style), "style 内容必须原样保留");
        assertTrue(minified.contains(pre), "pre 内容必须原样保留");
        assertTrue(minified.contains(textarea), "textarea 内容必须原样保留");
        assertTrue(minified.startsWith("<div> <script>"), "块外缩进应被压缩");
    }

    @Test
    void handlesCaseInsensitiveProtectedTagsAndUnclosedTail() {
        String html = "<DIV>\n   <SCRIPT>var x = 1;</SCRIPT>\n   <p>a   b</p>\n";
        String minified = HtmlMinifier.minify(html);

        assertTrue(minified.contains("<SCRIPT>var x = 1;</SCRIPT>"));
        assertEquals("<DIV> <SCRIPT>var x = 1;</SCRIPT> <p>a b</p>", minified);
    }

    @Test
    void keepsAttributesAndChineseIntact() {
        String html = "<a href=\"/x\"\n   title=\"查看 #标签 相关动态\"\n   onclick=\"event.stopPropagation()\">\n  #标签\n</a>";
        String minified = HtmlMinifier.minify(html);

        assertEquals("<a href=\"/x\" title=\"查看 #标签 相关动态\" onclick=\"event.stopPropagation()\"> #标签 </a>", minified);
    }
}
