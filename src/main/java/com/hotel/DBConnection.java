package com.hotel;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Enterprise Database Connection Manager
 * Supports dynamic environment variables, HikariCP connection pooling,
 * and seamless fallback to standard JDBC DriverManager.
 */
public class DBConnection {

    private static final Logger LOGGER = Logger.getLogger(DBConnection.class.getName());

    private static final String DEFAULT_HOST = "localhost";
    private static final String DEFAULT_PORT = "3306";
    private static final String DEFAULT_NAME = "hotel_booking";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASS = "";

    private static String dbUrl;
    private static String dbUser;
    private static String dbPass;

    private static Object hikariDataSource = null;
    private static boolean hikariAttempted = false;

    static {
        initConfiguration();
    }

    private static void initConfiguration() {
        String envUrl = System.getenv("DB_URL");
        if (envUrl == null || envUrl.isBlank()) {
            envUrl = System.getProperty("db.url");
        }

        if (envUrl != null && !envUrl.isBlank()) {
            dbUrl = envUrl.trim();
        } else {
            String host = getEnvOrDefault("DB_HOST", DEFAULT_HOST);
            String port = getEnvOrDefault("DB_PORT", DEFAULT_PORT);
            String name = getEnvOrDefault("DB_NAME", DEFAULT_NAME);
            dbUrl = String.format("jdbc:mysql://%s:%s/%s?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8",
                    host, port, name);
        }

        dbUser = getEnvOrDefault("DB_USER", DEFAULT_USER);
        dbPass = getEnvOrDefault("DB_PASS", DEFAULT_PASS);

        LOGGER.info(() -> "DBConnection initialized for URL: " + dbUrl.replaceAll(":[^:@/]+@", ":****@"));
    }

    private static String getEnvOrDefault(String key, String defaultValue) {
        String val = System.getenv(key);
        if (val == null || val.isBlank()) {
            val = System.getProperty(key.toLowerCase().replace('_', '.'));
        }
        return (val != null && !val.isBlank()) ? val.trim() : defaultValue;
    }

    /**
     * Obtains an active SQL connection from pool or driver manager.
     */
    public static Connection getConnection() throws Exception {
        // Try HikariCP pool if available
        if (!hikariAttempted) {
            initHikariPool();
        }

        if (hikariDataSource != null) {
            try {
                java.lang.reflect.Method getConnMethod = hikariDataSource.getClass().getMethod("getConnection");
                return (Connection) getConnMethod.invoke(hikariDataSource);
            } catch (Exception ex) {
                LOGGER.log(Level.WARNING, "HikariCP pool error, falling back to direct JDBC driver: " + ex.getMessage());
            }
        }

        // Standard JDBC connection fallback
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(dbUrl, dbUser, dbPass);
    }

    private static synchronized void initHikariPool() {
        if (hikariAttempted) return;
        hikariAttempted = true;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Class<?> configClass = Class.forName("com.zaxxer.hikari.HikariConfig");
            Class<?> dsClass = Class.forName("com.zaxxer.hikari.HikariDataSource");

            Object config = configClass.getDeclaredConstructor().newInstance();
            configClass.getMethod("setDriverClassName", String.class).invoke(config, "com.mysql.cj.jdbc.Driver");
            configClass.getMethod("setJdbcUrl", String.class).invoke(config, dbUrl);
            configClass.getMethod("setUsername", String.class).invoke(config, dbUser);
            configClass.getMethod("setPassword", String.class).invoke(config, dbPass);
            configClass.getMethod("setMaximumPoolSize", int.class).invoke(config, 20);
            configClass.getMethod("setMinimumIdle", int.class).invoke(config, 5);
            configClass.getMethod("setIdleTimeout", long.class).invoke(config, 300000L);
            configClass.getMethod("setConnectionTimeout", long.class).invoke(config, 20000L);
            configClass.getMethod("setPoolName", String.class).invoke(config, "GrandAureliaPool");

            hikariDataSource = dsClass.getConstructor(configClass).newInstance(config);
            LOGGER.info("HikariCP connection pool initialized successfully.");
        } catch (ClassNotFoundException e) {
            LOGGER.info("HikariCP not present in runtime classpath; using standard JDBC DriverManager.");
            hikariDataSource = null;
        } catch (Exception e) {
            LOGGER.log(Level.WARNING, "Failed to initialize HikariCP pool: " + e.getMessage(), e);
            hikariDataSource = null;
        }
    }

    /**
     * Helper to test database connectivity
     */
    public static boolean testConnection() {
        try (Connection c = getConnection()) {
            return c != null && !c.isClosed();
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Database connection test failed: " + e.getMessage());
            return false;
        }
    }
}