package com.campus.lostfound.util;

import java.io.IOException;
import java.io.InputStream;
import java.util.function.Consumer;
import java.util.function.Function;

import org.apache.ibatis.io.Resources;
import org.apache.ibatis.session.SqlSession;
import org.apache.ibatis.session.SqlSessionFactory;
import org.apache.ibatis.session.SqlSessionFactoryBuilder;

/**
 * MyBatis 会话工厂工具。
 *
 * <p>本项目的依赖 jar 中并不包含 mybatis-spring 适配包，因此没有采用
 * SqlSessionFactoryBean 的方式，而是按 MyBatis 原生用法自行构建
 * SqlSessionFactory（单例），并在 Service 层通过本工具统一开关会话：</p>
 *
 * <ul>
 *   <li>{@link #query(Function)} —— 只读查询，不提交事务；</li>
 *   <li>{@link #update(Function)} —— 增删改操作，执行后提交事务。</li>
 * </ul>
 */
public final class MyBatisUtil {

    private static final SqlSessionFactory FACTORY = buildFactory();

    private MyBatisUtil() {
    }

    private static SqlSessionFactory buildFactory() {
        try (InputStream input = Resources.getResourceAsStream("mybatis-config.xml")) {
            return new SqlSessionFactoryBuilder().build(input);
        } catch (IOException e) {
            throw new ExceptionInInitializerError("加载 mybatis-config.xml 失败：" + e.getMessage());
        }
    }

    private static SqlSession openSession() {
        return FACTORY.openSession(false);
    }

    /**
     * 执行一次只读查询。
     */
    public static <T> T query(Function<SqlSession, T> work) {
        try (SqlSession session = openSession()) {
            return work.apply(session);
        }
    }

    /**
     * 执行一次写操作并提交事务。
     */
    public static <T> T update(Function<SqlSession, T> work) {
        try (SqlSession session = openSession()) {
            T result = work.apply(session);
            session.commit();
            return result;
        }
    }

    /**
     * 执行一次没有返回值的写操作并提交事务。
     */
    public static void execute(Consumer<SqlSession> work) {
        try (SqlSession session = openSession()) {
            work.accept(session);
            session.commit();
        }
    }
}
