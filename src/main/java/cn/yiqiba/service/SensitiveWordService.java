package cn.yiqiba.service;

import cn.yiqiba.dao.SensitiveWordDao;
import cn.yiqiba.dao.impl.SensitiveWordDaoImpl;
import cn.yiqiba.entity.SensitiveWord;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.Dfa;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 分级敏感词：懒加载词库 + 热加载，提供命中检测。 */
public class SensitiveWordService {

    private static final List<String> LEVELS = Arrays.asList("LOW", "MEDIUM", "HIGH");

    private final SensitiveWordDao dao = new SensitiveWordDaoImpl();
    private final Object lock = new Object();

    private volatile Dfa dfa;
    private volatile List<SensitiveWord> words = new ArrayList<>();

    private Dfa dfa() {
        Dfa current = dfa;
        if (current == null) {
            synchronized (lock) {
                if (dfa == null) {
                    reloadLocked();
                }
                current = dfa;
            }
        }
        return current;
    }

    /** 重新载入词库并重建 DFA。 */
    public void reload() {
        synchronized (lock) {
            reloadLocked();
        }
    }

    private void reloadLocked() {
        List<SensitiveWord> list = dao.listAll();
        words = list;
        dfa = new Dfa(list);
    }

    /** 检测文本，空文本返回无命中结果。 */
    public Dfa.Result check(String text) {
        return dfa().scan(text == null ? "" : text);
    }

    /** 按等级 / 关键词过滤（内存过滤）。 */
    public List<SensitiveWord> list(String level, String keyword) {
        if (dfa == null) {
            reload();
        }
        String lv = level == null ? "" : level.trim().toUpperCase();
        String kw = keyword == null ? "" : keyword.trim().toLowerCase();
        List<SensitiveWord> result = new ArrayList<>();
        for (SensitiveWord w : words) {
            if (!lv.isEmpty() && !lv.equals(w.getLevel())) {
                continue;
            }
            if (!kw.isEmpty() && (w.getWord() == null || !w.getWord().toLowerCase().contains(kw))) {
                continue;
            }
            result.add(w);
        }
        return result;
    }

    public SensitiveWord find(long wordId) {
        return dao.findById(wordId);
    }

    public void add(String word, String level, String category) throws BusinessException {
        SensitiveWord entity = validatedWord(word, level, category);
        if (dao.findByWord(entity.getWord()) != null) {
            throw new BusinessException("该敏感词已存在");
        }
        dao.insert(entity);
        reload();
    }

    public void update(long wordId, String word, String level, String category) throws BusinessException {
        SensitiveWord entity = validatedWord(word, level, category);
        SensitiveWord duplicate = dao.findByWord(entity.getWord());
        if (duplicate != null && !duplicate.getWordId().equals(wordId)) {
            throw new BusinessException("该敏感词已存在");
        }
        entity.setWordId(wordId);
        if (dao.update(entity) == 0) {
            throw new BusinessException("敏感词不存在或已被删除");
        }
        reload();
    }

    private SensitiveWord validatedWord(String word, String level, String category) throws BusinessException {
        String value = word == null ? "" : word.trim();
        if (value.isEmpty()) {
            throw new BusinessException("请输入敏感词");
        }
        if (value.length() > 50) {
            throw new BusinessException("敏感词不能超过 50 个字");
        }
        String lv = level == null ? "" : level.trim().toUpperCase();
        if (!LEVELS.contains(lv)) {
            throw new BusinessException("敏感词等级不正确");
        }
        SensitiveWord entity = new SensitiveWord();
        entity.setWord(value);
        entity.setLevel(lv);
        entity.setCategory(category == null || category.trim().isEmpty() ? null : category.trim());
        return entity;
    }

    public void delete(long wordId) {
        dao.delete(wordId);
        reload();
    }

    public Map<String, Object> stats() {
        Map<String, Object> map = new LinkedHashMap<>();
        map.put("total", dao.countAll());
        map.put("high", dao.countByLevel("HIGH"));
        map.put("medium", dao.countByLevel("MEDIUM"));
        map.put("low", dao.countByLevel("LOW"));
        return map;
    }
}
