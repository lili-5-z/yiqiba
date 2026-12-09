package cn.yiqiba.dao;

import cn.yiqiba.util.DateFriendlyRowProcessor;
import cn.yiqiba.util.JdbcUtils;
import org.apache.commons.dbutils.QueryRunner;
import org.apache.commons.dbutils.handlers.BeanHandler;
import org.apache.commons.dbutils.handlers.BeanListHandler;
import org.apache.commons.dbutils.handlers.MapHandler;
import org.apache.commons.dbutils.handlers.MapListHandler;

import java.util.List;

/** DAO 基类：DBUtils + DBCP 连接池，自动关闭底层资源。 */
public abstract class BaseDao {

    protected final QueryRunner qr = new QueryRunner(JdbcUtils.getDataSource());

    protected <T> BeanListHandler<T> beanList(Class<T> type) {
        return new BeanListHandler<>(type, DateFriendlyRowProcessor.INSTANCE);
    }

    protected <T> BeanHandler<T> bean(Class<T> type) {
        return new BeanHandler<>(type, DateFriendlyRowProcessor.INSTANCE);
    }

    protected MapHandler map() {
        return new MapHandler(DateFriendlyRowProcessor.INSTANCE);
    }

    protected MapListHandler mapList() {
        return new MapListHandler(DateFriendlyRowProcessor.INSTANCE);
    }

    protected static <T> T first(List<T> list) {
        return list == null || list.isEmpty() ? null : list.get(0);
    }
}
