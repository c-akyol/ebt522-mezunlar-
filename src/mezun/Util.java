package mezun;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Base64;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** JSP sayfalarında kullanılan yardımcı metotlar. */
public final class Util {
    private Util() {}

    public static final ZoneId VARSAYILAN_SAAT_DILIMI = ZoneId.of("Europe/Istanbul");
    private static final DateTimeFormatter TARIH_SAAT = DateTimeFormatter.ofPattern("dd.MM.yyyy HH:mm");
    private static final DateTimeFormatter TARIH = DateTimeFormatter.ofPattern("dd.MM.yyyy");

    // ---------------- HTML ----------------

    /** HTML kaçışı: kullanıcıdan gelen her metin sayfaya bununla yazılır. */
    public static String h(Object o) {
        if (o == null) return "";
        String s = o.toString();
        StringBuilder sb = new StringBuilder(s.length() + 16);
        for (char ch : s.toCharArray()) {
            switch (ch) {
                case '<' -> sb.append("&lt;");
                case '>' -> sb.append("&gt;");
                case '&' -> sb.append("&amp;");
                case '"' -> sb.append("&quot;");
                case '\'' -> sb.append("&#39;");
                default -> sb.append(ch);
            }
        }
        return sb.toString();
    }

    /** Kaçış + satır sonlarını <br> yapar (mesaj gövdeleri için). */
    public static String metin(String s) {
        return h(s).replace("\r\n", "\n").replace("\n", "<br>");
    }

    public static boolean bos(String s) {
        return s == null || s.trim().isEmpty();
    }

    public static String kirp(String s) {
        return s == null ? null : s.trim();
    }

    /** Boş metni null yapar (veritabanına boş string yerine NULL yazmak için). */
    public static String nullIfBos(String s) {
        return bos(s) ? null : s.trim();
    }

    public static int sayi(String s, int varsayilan) {
        try {
            return Integer.parseInt(s.trim());
        } catch (Exception e) {
            return varsayilan;
        }
    }

    public static double ondalik(String s, double varsayilan) {
        try {
            double d = Double.parseDouble(s.trim());
            return Double.isFinite(d) ? d : varsayilan;
        } catch (Exception e) {
            return varsayilan;
        }
    }

    // ---------------- Tarih / saat ----------------

    /**
     * İstemcinin saat dilimini çözer. Tarayıcı, app.js içinde "tz" çerezine
     * Intl API ile bulduğu saat dilimini (ör. "Europe/Istanbul") yazar.
     */
    public static ZoneId dilim(String cerez) {
        if (bos(cerez)) return VARSAYILAN_SAAT_DILIMI;
        try {
            return ZoneId.of(java.net.URLDecoder.decode(cerez, java.nio.charset.StandardCharsets.UTF_8));
        } catch (Exception e) {
            return VARSAYILAN_SAAT_DILIMI;
        }
    }

    /**
     * Sunucu zamanını (veritabanında UTC olarak tutulan) istemcinin saat dilimine çevirip
     * &lt;time&gt; etiketiyle yazar. datetime niteliğindeki ISO değer sayesinde JavaScript
     * de çerez henüz yoksa ilk açılışta saati yerel saate düzeltir.
     */
    public static String zaman(Timestamp ts, ZoneId dilim) {
        if (ts == null) return "";
        ZonedDateTime z = ts.toInstant().atZone(dilim);
        return "<time class=\"yerel\" datetime=\"" + ts.toInstant() + "\">" + TARIH_SAAT.format(z) + "</time>";
    }

    public static String tarih(java.sql.Date d) {
        return d == null ? "" : TARIH.format(d.toLocalDate());
    }

    // ---------------- Şifre ----------------

    private static final SecureRandom RASTGELE = new SecureRandom();
    private static final int TEKRAR = 120_000;

    /** PBKDF2 ile tuzlanmış şifre özeti: "pbkdf2$tekrar$tuz$özet" */
    public static String sifreOzeti(String sifre) {
        byte[] tuz = new byte[16];
        RASTGELE.nextBytes(tuz);
        byte[] ozet = pbkdf2(sifre, tuz, TEKRAR);
        Base64.Encoder b = Base64.getEncoder();
        return "pbkdf2$" + TEKRAR + "$" + b.encodeToString(tuz) + "$" + b.encodeToString(ozet);
    }

    public static boolean sifreDogrula(String sifre, String kayitli) {
        if (sifre == null || kayitli == null) return false;
        String[] p = kayitli.split("\\$");
        if (p.length != 4) return false;
        Base64.Decoder b = Base64.getDecoder();
        byte[] beklenen = b.decode(p[3]);
        byte[] ozet = pbkdf2(sifre, b.decode(p[2]), Integer.parseInt(p[1]));
        return MessageDigest.isEqual(beklenen, ozet);
    }

    private static byte[] pbkdf2(String sifre, byte[] tuz, int tekrar) {
        try {
            PBEKeySpec spec = new PBEKeySpec(sifre.toCharArray(), tuz, tekrar, 256);
            return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    // ---------------- YouTube ----------------

    private static final Pattern YT = Pattern.compile(
            "(?:youtube\\.com/(?:watch\\?(?:.*&)?v=|embed/|shorts/|live/)|youtu\\.be/)([A-Za-z0-9_-]{11})");
    private static final Pattern YT_ID = Pattern.compile("[A-Za-z0-9_-]{11}");

    /** YouTube bağlantısından (veya doğrudan kimlikten) 11 karakterlik video kimliğini çıkarır. */
    public static String youtubeId(String girdi) {
        if (bos(girdi)) return null;
        String s = girdi.trim();
        if (YT_ID.matcher(s).matches()) return s;
        Matcher m = YT.matcher(s);
        return m.find() ? m.group(1) : null;
    }

    // ---------------- Diğer ----------------

    public static String webAdresi(String s) {
        if (bos(s)) return null;
        s = s.trim();
        return s.startsWith("http://") || s.startsWith("https://") ? s : "https://" + s;
    }

    public static boolean epostaGecerli(String s) {
        return s != null && s.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    }
}
