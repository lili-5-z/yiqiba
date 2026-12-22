package cn.yiqiba.util;

import cn.yiqiba.entity.SensitiveWord;
import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class DfaTest {

    private static SensitiveWord word(String text, String level) {
        SensitiveWord sw = new SensitiveWord();
        sw.setWord(text);
        sw.setLevel(level);
        return sw;
    }

    private static Dfa dfa(SensitiveWord... words) {
        return new Dfa(Arrays.asList(words));
    }

    @Test
    void levelOfMapsNamesCaseInsensitively() {
        assertEquals(Dfa.LEVEL_HIGH, Dfa.levelOf("HIGH"));
        assertEquals(Dfa.LEVEL_HIGH, Dfa.levelOf("high"));
        assertEquals(Dfa.LEVEL_MEDIUM, Dfa.levelOf("Medium"));
        assertEquals(Dfa.LEVEL_LOW, Dfa.levelOf("low"));
        assertEquals(Dfa.LEVEL_NONE, Dfa.levelOf("UNKNOWN"));
        assertEquals(Dfa.LEVEL_NONE, Dfa.levelOf(null));
    }

    @Test
    void emptyDictionaryAndNullDictionaryAreSafe() {
        Dfa.Result fromNull = new Dfa(null).scan("任意内容");
        assertEquals(Dfa.LEVEL_NONE, fromNull.getLevel());
        assertFalse(fromNull.hasHit());
        assertEquals("任意内容", fromNull.getMasked());
        assertTrue(fromNull.getHits().isEmpty());

        Dfa.Result fromEmpty = dfa().scan(null);
        assertEquals(Dfa.LEVEL_NONE, fromEmpty.getLevel());
        assertEquals("", fromEmpty.getMasked());
    }

    @Test
    void ignoresBlankInvalidAndUnknownWords() {
        List<SensitiveWord> words = new ArrayList<>();
        words.add(null);
        words.add(word(null, "HIGH"));
        words.add(word("   ", "HIGH"));
        words.add(word("未知等级", "SOMETHING"));
        Dfa dfa = new Dfa(words);

        Dfa.Result result = dfa.scan("这里没有敏感内容");
        assertEquals(Dfa.LEVEL_NONE, result.getLevel());
        assertEquals("这里没有敏感内容", result.getMasked());
    }

    @Test
    void scanReturnsHighestLevelAndMasksHitCharacters() {
        Dfa dfa = dfa(
                word("广告", "LOW"),
                word("代考", "MEDIUM"),
                word("违禁", "HIGH"));

        Dfa.Result medium = dfa.scan("有人在发广告");
        assertEquals(Dfa.LEVEL_MEDIUM, dfa.scan("提供代考服务").getLevel());
        assertEquals(Dfa.LEVEL_LOW, medium.getLevel());
        assertTrue(medium.isLow());
        assertFalse(medium.isMedium());
        assertFalse(medium.isHigh());
        assertEquals("有人在发**", medium.getMasked());
        assertEquals(Arrays.asList("广告"), medium.getHits());

        Dfa.Result high = dfa.scan("出售违禁物品还有广告");
        assertEquals(Dfa.LEVEL_HIGH, high.getLevel());
        assertTrue(high.isHigh());
        assertEquals("出售**物品还有**", high.getMasked());
        assertTrue(high.hitSet().contains("违禁"));
        assertTrue(high.hitSet().contains("广告"));
    }

    @Test
    void scanIsCaseInsensitiveAndKeepsOriginalTextShape() {
        Dfa dfa = dfa(word("BadWord", "MEDIUM"));

        Dfa.Result result = dfa.scan("This is badword and BADWORD!");
        assertEquals(Dfa.LEVEL_MEDIUM, result.getLevel());
        assertEquals("This is ******* and *******!", result.getMasked());
        assertEquals(Arrays.asList("BadWord"), result.getHits());
    }

    @Test
    void repeatedHitsAreDeduplicatedButAllOccurrencesMasked() {
        Dfa dfa = dfa(word("坏", "LOW"));

        Dfa.Result result = dfa.scan("坏坏坏");
        assertEquals(1, result.getHits().size());
        assertEquals("***", result.getMasked());
    }

    @Test
    void overlappingWordsMaskTheWholeMatchedSpan() {
        Dfa dfa = dfa(
                word("ab", "LOW"),
                word("abc", "HIGH"));

        Dfa.Result result = dfa.scan("xxabcxx");
        assertEquals(Dfa.LEVEL_HIGH, result.getLevel());
        assertEquals("xx***xx", result.getMasked());
        assertTrue(result.hitSet().contains("ab"));
        assertTrue(result.hitSet().contains("abc"));

        String masked = dfa.mask("xxabcxx");
        assertEquals("xx***xx", masked);
    }

    @Test
    void longWordDoesNotBleedIntoNeighbouringText() {
        Dfa dfa = dfa(word("坏词", "HIGH"));

        Dfa.Result result = dfa.scan("坏词尾");
        assertEquals("**尾", result.getMasked());
    }

    @Test
    void wordsWithSurroundingSpacesAreTrimmed() {
        Dfa dfa = dfa(word("  敏感  ", "LOW"));

        Dfa.Result result = dfa.scan("这是敏感内容");
        assertEquals(Dfa.LEVEL_LOW, result.getLevel());
        assertEquals("这是**内容", result.getMasked());
    }
}
