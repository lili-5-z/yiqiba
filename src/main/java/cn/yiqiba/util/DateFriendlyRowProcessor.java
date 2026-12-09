package cn.yiqiba.util;

import org.apache.commons.dbutils.BasicRowProcessor;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.Map;

/**
 * 把 Map 查询结果里的 java.time 日期值转换回 java.sql.* 类型，
 * 使 JSP 的 fmt:formatDate 能正常格式化。
 */
public class DateFriendlyRowProcessor extends BasicRowProcessor {

    public static final DateFriendlyRowProcessor INSTANCE = new DateFriendlyRowProcessor();

    public DateFriendlyRowProcessor() {
        super(new DateFriendlyBeanProcessor());
    }

    @Override
    public Map<String, Object> toMap(ResultSet rs) throws SQLException {
        Map<String, Object> map = super.toMap(rs);
        for (Map.Entry<String, Object> entry : map.entrySet()) {
            Object value = entry.getValue();
            if (value instanceof LocalDateTime) {
                entry.setValue(Timestamp.valueOf((LocalDateTime) value));
            } else if (value instanceof LocalDate) {
                entry.setValue(java.sql.Date.valueOf((LocalDate) value));
            } else if (value instanceof LocalTime) {
                entry.setValue(Time.valueOf((LocalTime) value));
            }
        }
        return map;
    }
}
