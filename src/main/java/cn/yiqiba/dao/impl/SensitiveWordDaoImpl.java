package cn.yiqiba.dao.impl;

import cn.yiqiba.dao.BaseDao;
import cn.yiqiba.dao.SensitiveWordDao;
import cn.yiqiba.entity.SensitiveWord;
import org.apache.commons.dbutils.handlers.ScalarHandler;

import java.util.List;

public class SensitiveWordDaoImpl extends BaseDao implements SensitiveWordDao {

    @Override
    public List<SensitiveWord> listAll() {
        try {
            return qr.query("SELECT * FROM sensitive_word ORDER BY word_id", beanList(SensitiveWord.class));
        } catch (Exception e) {
            throw new RuntimeException("查询敏感词失败", e);
        }
    }

    @Override
    public SensitiveWord findByWord(String word) {
        try {
            return qr.query("SELECT * FROM sensitive_word WHERE word=?", bean(SensitiveWord.class), word);
        } catch (Exception e) {
            throw new RuntimeException("查询敏感词失败", e);
        }
    }

    @Override
    public long insert(SensitiveWord word) {
        try {
            Number key = qr.insert("INSERT INTO sensitive_word(word,level,category) VALUES(?,?,?)",
                    new ScalarHandler<Number>(), word.getWord(), word.getLevel(), word.getCategory());
            return key == null ? 0L : key.longValue();
        } catch (Exception e) {
            throw new RuntimeException("新增敏感词失败", e);
        }
    }

    @Override
    public SensitiveWord findById(long wordId) {
        try {
            return qr.query("SELECT * FROM sensitive_word WHERE word_id=?", bean(SensitiveWord.class), wordId);
        } catch (Exception e) {
            throw new RuntimeException("查询敏感词失败", e);
        }
    }

    @Override
    public int update(SensitiveWord word) {
        try {
            return qr.update("UPDATE sensitive_word SET word=?,level=?,category=? WHERE word_id=?",
                    word.getWord(), word.getLevel(), word.getCategory(), word.getWordId());
        } catch (Exception e) {
            throw new RuntimeException("更新敏感词失败", e);
        }
    }

    @Override
    public int delete(long wordId) {
        try {
            return qr.update("DELETE FROM sensitive_word WHERE word_id=?", wordId);
        } catch (Exception e) {
            throw new RuntimeException("删除敏感词失败", e);
        }
    }

    @Override
    public int countByLevel(String level) {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM sensitive_word WHERE level=?",
                    new ScalarHandler<Long>(), level);
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计敏感词失败", e);
        }
    }

    @Override
    public int countAll() {
        try {
            Long n = qr.query("SELECT COUNT(*) FROM sensitive_word", new ScalarHandler<Long>());
            return n == null ? 0 : n.intValue();
        } catch (Exception e) {
            throw new RuntimeException("统计敏感词失败", e);
        }
    }
}
