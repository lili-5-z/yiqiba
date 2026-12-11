package cn.yiqiba.dao;

import cn.yiqiba.entity.SensitiveWord;

import java.util.List;

public interface SensitiveWordDao {
    List<SensitiveWord> listAll();

    SensitiveWord findByWord(String word);

    SensitiveWord findById(long wordId);

    long insert(SensitiveWord word);

    int update(SensitiveWord word);

    int delete(long wordId);

    int countByLevel(String level);

    int countAll();
}
