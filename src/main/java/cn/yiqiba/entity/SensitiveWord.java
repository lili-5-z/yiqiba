package cn.yiqiba.entity;

import java.util.Date;

/** 敏感词，对应 sensitive_word 表。 */
public class SensitiveWord {
    private Long wordId;
    private String word;
    private String level;
    private String category;
    private Date createTime;

    public Long getWordId() { return wordId; }
    public void setWordId(Long wordId) { this.wordId = wordId; }
    public String getWord() { return word; }
    public void setWord(String word) { this.word = word; }
    public String getLevel() { return level; }
    public void setLevel(String level) { this.level = level; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }
}
