package cn.yiqiba.util;

import org.apache.commons.dbutils.GenerousBeanProcessor;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

/**
 * MySQL Connector/J 8 默认把 DATETIME/DATE 列读取为 java.time 类型，
 * 而 JSP 的 fmt:formatDate 与实体类的 java.util.Date 字段只接受旧日期类型。
 * 这里在映射为实体时把 java.time 值转换回 java.sql.* 类型。
 */
public class DateFriendlyBeanProcessor extends GenerousBeanProcessor {

    @Override
    protected Object processColumn(ResultSet rs, int index, Class<?> propType) throws SQLException {
        Object value = super.processColumn(rs, index, propType);
        if (value instanceof LocalDateTime) {
            return Timestamp.valueOf((LocalDateTime) value);
        }
        if (value instanceof LocalDate) {
            return java.sql.Date.valueOf((LocalDate) value);
        }
        if (value instanceof LocalTime) {
            return Time.valueOf((LocalTime) value);
        }
        return value;
    }
}
