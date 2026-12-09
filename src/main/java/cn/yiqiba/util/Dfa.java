package cn.yiqiba.util;

import cn.yiqiba.entity.SensitiveWord;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 分级敏感词 DFA（前缀树）。
 * 命中等级：0 无 / 1 低危 / 2 中危 / 3 高危；同时返回打码后的文本。
 */
public final class Dfa {

    public static final int LEVEL_NONE = 0;
    public static final int LEVEL_LOW = 1;
    public static final int LEVEL_MEDIUM = 2;
    public static final int LEVEL_HIGH = 3;

    private final Node root = new Node();

    public Dfa(List<SensitiveWord> words) {
        if (words == null) {
            return;
        }
        for (SensitiveWord sw : words) {
            if (sw == null || sw.getWord() == null || sw.getWord().trim().isEmpty()) {
                continue;
            }
            int level = levelOf(sw.getLevel());
            if (level == LEVEL_NONE) {
                continue;
            }
            String word = sw.getWord().trim();
            Node node = root;
            for (int i = 0; i < word.length(); i++) {
                char c = Character.toLowerCase(word.charAt(i));
                Node next = node.children.get(c);
                if (next == null) {
                    next = new Node();
                    node.children.put(c, next);
                }
                node = next;
            }
            if (level > node.level) {
                node.level = level;
                node.word = word;
            }
        }
    }

    public static int levelOf(String name) {
        if ("HIGH".equalsIgnoreCase(name)) {
            return LEVEL_HIGH;
        }
        if ("MEDIUM".equalsIgnoreCase(name)) {
            return LEVEL_MEDIUM;
        }
        if ("LOW".equalsIgnoreCase(name)) {
            return LEVEL_LOW;
        }
        return LEVEL_NONE;
    }

    /** 扫描文本，返回最高命中等级、命中词与打码文本。 */
    public Result scan(String text) {
        String source = text == null ? "" : text;
        int len = source.length();
        char[] lower = new char[len];
        for (int i = 0; i < len; i++) {
            lower[i] = Character.toLowerCase(source.charAt(i));
        }
        char[] chars = source.toCharArray();
        boolean[] marked = new boolean[len];
        Set<String> hits = new LinkedHashSet<>();
        int max = LEVEL_NONE;

        for (int i = 0; i < len; i++) {
            Node node = root;
            for (int j = i; j < len; j++) {
                node = node.children.get(lower[j]);
                if (node == null) {
                    break;
                }
                if (node.level > 0) {
                    if (node.level > max) {
                        max = node.level;
                    }
                    if (node.word != null) {
                        hits.add(node.word);
                    }
                    for (int k = i; k <= j && k < len; k++) {
                        marked[k] = true;
                    }
                }
            }
        }
        for (int i = 0; i < len; i++) {
            if (marked[i]) {
                chars[i] = '*';
            }
        }
        return new Result(max, new ArrayList<>(hits), new String(chars));
    }

    /** 仅打码。 */
    public String mask(String text) {
        return scan(text).getMasked();
    }

    private static final class Node {
        private final Map<Character, Node> children = new HashMap<>();
        private int level = LEVEL_NONE;
        private String word;
    }

    public static final class Result {
        private final int level;
        private final List<String> hits;
        private final String masked;

        public Result(int level, List<String> hits, String masked) {
            this.level = level;
            this.hits = hits == null ? new ArrayList<String>() : hits;
            this.masked = masked == null ? "" : masked;
        }

        public int getLevel() { return level; }
        public List<String> getHits() { return hits; }
        public String getMasked() { return masked; }

        public boolean isHigh() { return level >= LEVEL_HIGH; }
        public boolean isMedium() { return level == LEVEL_MEDIUM; }
        public boolean isLow() { return level == LEVEL_LOW; }
        public boolean hasHit() { return level > LEVEL_NONE; }

        public Set<String> hitSet() { return new HashSet<>(hits); }
    }
}
