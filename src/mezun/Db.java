package mezun;

import java.io.InputStream;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.sql.*;
import java.util.Properties;

/**
 * PostgreSQL bağlantısı ve ilk kurulum (tablolar + örnek veriler).
 *
 * Bağlantı bilgileri ortam değişkenlerinden okunur:
 *   DATABASE_URL  -> postgresql://kullanici:sifre@sunucu:port/veritabani?sslmode=require  (Neon/Render biçimi)
 *   veya DB_URL, DB_USER, DB_PASS (JDBC biçimi)
 * Hiçbiri yoksa yerel geliştirme için jdbc:postgresql://localhost:5433/postgres kullanılır.
 */
public final class Db {
    private static volatile boolean hazir = false;
    private static String jdbcUrl;
    private static final Properties props = new Properties();

    private Db() {}

    static {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("PostgreSQL JDBC sürücüsü bulunamadı", e);
        }
        String dbUrl = System.getenv("DATABASE_URL");
        if (dbUrl != null && !dbUrl.isBlank()) {
            URI u = URI.create(dbUrl.trim());
            String host = u.getHost();
            int port = u.getPort() == -1 ? 5432 : u.getPort();
            jdbcUrl = "jdbc:postgresql://" + host + ":" + port + u.getRawPath()
                    + (u.getRawQuery() != null ? "?" + u.getRawQuery() : "");
            if (u.getRawUserInfo() != null) {
                String[] ui = u.getRawUserInfo().split(":", 2);
                props.setProperty("user", java.net.URLDecoder.decode(ui[0], StandardCharsets.UTF_8));
                if (ui.length > 1) props.setProperty("password", java.net.URLDecoder.decode(ui[1], StandardCharsets.UTF_8));
            }
        } else {
            jdbcUrl = env("DB_URL", "jdbc:postgresql://localhost:5433/postgres");
            props.setProperty("user", env("DB_USER", "postgres"));
            props.setProperty("password", env("DB_PASS", ""));
        }
    }

    private static String env(String k, String d) {
        String v = System.getenv(k);
        return v == null || v.isBlank() ? d : v;
    }

    /** Yeni bir veritabanı bağlantısı açar (try-with-resources ile kapatılmalı). */
    public static Connection baglan() throws SQLException {
        Connection c = DriverManager.getConnection(jdbcUrl, props);
        if (!hazir) kur(c);
        return c;
    }

    private static synchronized void kur(Connection c) throws SQLException {
        if (hazir) return;
        try (InputStream in = Db.class.getResourceAsStream("schema.sql");
             Statement st = c.createStatement()) {
            String sql = new String(in.readAllBytes(), StandardCharsets.UTF_8);
            for (String parca : sql.split(";\\s*\\n")) {
                if (!parca.isBlank()) st.execute(parca);
            }
        } catch (java.io.IOException e) {
            throw new SQLException("schema.sql okunamadı", e);
        }
        OrnekVeri.yukle(c);
        hazir = true;
    }

    /** Tek bir sayı döndüren sorgular için kısayol (ör. COUNT). */
    public static long sayi(Connection c, String sql, Object... p) throws SQLException {
        try (PreparedStatement ps = hazirla(c, sql, p); ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getLong(1) : 0;
        }
    }

    public static PreparedStatement hazirla(Connection c, String sql, Object... p) throws SQLException {
        PreparedStatement ps = c.prepareStatement(sql);
        for (int i = 0; i < p.length; i++) ps.setObject(i + 1, p[i]);
        return ps;
    }

    public static int calistir(Connection c, String sql, Object... p) throws SQLException {
        try (PreparedStatement ps = hazirla(c, sql, p)) {
            return ps.executeUpdate();
        }
    }
}
