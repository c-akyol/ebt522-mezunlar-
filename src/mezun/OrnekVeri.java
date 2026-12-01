package mezun;

import java.awt.*;
import java.awt.image.BufferedImage;
import java.sql.*;

/**
 * Veritabanı boşsa siteyi denemek için örnek veriler ekler:
 *   Admin : admin@mezunlar.com / admin123
 *   Üye   : uye@mezunlar.com   / uye123
 * Diğer örnek kişilerin şifresi: 123456
 */
final class OrnekVeri {
    private OrnekVeri() {}

    static void yukle(Connection c) throws SQLException {
        if (Db.sayi(c, "SELECT COUNT(*) FROM uyeler") > 0) return;

        // ad, soyad, eposta, şifre, cinsiyet, doğum, şehir, hobiler, adres, telefon, okul, iş, yıl, web, facebook, twitter, hakkında, rol
        Object[][] kisiler = {
                {"Site", "Yöneticisi", "admin@mezunlar.com", "admin123", "Erkek", "1998-03-12", "Sakarya",
                        "Kitap,Bilgisayar", "Serdivan / Sakarya", "0555 000 00 00", "Sakarya Üniversitesi (Y. Lisans)",
                        "Yazılım Geliştirici", 2020, "", "", "", "Sitenin yöneticisiyim. Sorun olursa forumdan yazın.", "admin"},
                {"Deneme", "Üye", "uye@mezunlar.com", "uye123", "Kadın", "1999-07-01", "İstanbul",
                        "Müzik,Seyahat", "Kadıköy / İstanbul", "0555 111 11 11", "", "Öğretmen", 2021, "", "", "",
                        "Normal kullanıcı hesabı ile siteyi deneyebilirsiniz.", "uye"},
                {"Ayşe", "Yılmaz", "ayse@mezunlar.com", "123456", "Kadın", "1999-02-14", "Ankara", "Spor,Fotoğraf",
                        "Çankaya / Ankara", "0532 222 22 22", "ODTÜ (Doktora)", "Araştırma Görevlisi", 2021,
                        "ayseyilmaz.dev", "ayse.yilmaz", "@ayseyilmaz", "Bilgisayar destekli eğitim üzerine çalışıyorum.", "uye"},
                {"Mehmet", "Kaya", "mehmet@mezunlar.com", "123456", "Erkek", "1998-11-30", "İzmir", "Bilgisayar,Spor",
                        "Bornova / İzmir", "0533 333 33 33", "", "Bilişim Teknolojileri Öğretmeni", 2020, "",
                        "mehmetkaya", "@mkaya", "MEB'de BT öğretmeniyim.", "uye"},
                {"Zeynep", "Demir", "zeynep@mezunlar.com", "123456", "Kadın", "2000-05-09", "Sakarya", "Müzik,Kitap",
                        "Adapazarı / Sakarya", "0534 444 44 44", "Sakarya Üniversitesi (Y. Lisans)", "Öğretim Tasarımcısı", 2022,
                        "", "", "@zeynepdemir", "E-öğrenme içerikleri hazırlıyorum.", "uye"},
                {"Can", "Öztürk", "can@mezunlar.com", "123456", "Erkek", "1999-09-21", "Antalya", "Seyahat,Fotoğraf",
                        "Muratpaşa / Antalya", "0535 555 55 55", "", "Front-end Geliştirici", 2021, "canozturk.net",
                        "can.ozturk", "", "Uzaktan çalışıyorum, fırsat buldukça geziyorum.", "uye"},
                {"Elif", "Şahin", "elif@mezunlar.com", "123456", "Kadın", "1998-12-03", "Bursa", "Kitap,Seyahat",
                        "Nilüfer / Bursa", "0536 666 66 66", "Uludağ Üniversitesi (Doktora)", "Akademisyen", 2020,
                        "", "elif.sahin", "@elifsahin", "Eğitim teknolojileri alanında doktora yapıyorum.", "uye"},
                {"Burak", "Arslan", "burak@mezunlar.com", "123456", "Erkek", "2000-01-17", "Kocaeli", "Spor,Bilgisayar",
                        "İzmit / Kocaeli", "0537 777 77 77", "", "Sistem Yöneticisi", 2022, "", "", "@burakarslan",
                        "Bir bankanın BT biriminde çalışıyorum.", "uye"},
        };

        String ekle = "INSERT INTO uyeler (ad, soyad, eposta, sifre_hash, cinsiyet, dogum_tarihi, sehir, hobiler, adres,"
                + " telefon, okul, is_bilgisi, mezuniyet_yili, web, facebook, twitter, hakkinda, rol, bulten)"
                + " VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,true) RETURNING id";
        int[] idler = new int[kisiler.length];
        for (int i = 0; i < kisiler.length; i++) {
            Object[] k = kisiler[i];
            try (PreparedStatement ps = c.prepareStatement(ekle)) {
                ps.setString(1, (String) k[0]);
                ps.setString(2, (String) k[1]);
                ps.setString(3, (String) k[2]);
                ps.setString(4, Util.sifreOzeti((String) k[3]));
                ps.setString(5, (String) k[4]);
                ps.setDate(6, Date.valueOf((String) k[5]));
                for (int j = 6; j <= 11; j++) ps.setString(j + 1, Util.nullIfBos((String) k[j]));
                ps.setInt(13, (Integer) k[12]);
                for (int j = 13; j <= 17; j++) ps.setString(j + 1, Util.nullIfBos((String) k[j]));
                try (ResultSet rs = ps.executeQuery()) {
                    rs.next();
                    idler[i] = rs.getInt(1);
                }
            }
        }

        String[][] forum = {
                {"Hoş geldiniz!", "Sınıfımızın mezunlar platformu açıldı. Kayıt olup bilgilerinizi güncellemeyi unutmayın."},
                {"Mezuniyet buluşması", "Bu yaz bir buluşma düzenleyelim mi? Tarih ve yer önerilerinizi bekliyorum."},
                {"İş ilanı", "Çalıştığım firma front-end geliştirici arıyor, ilgilenen olursa bana yazsın."},
                {"Ders notları", "İleri Web Programlama ders notlarını arşivledim, isteyen olursa paylaşabilirim."},
        };
        for (int i = 0; i < forum.length; i++) {
            Db.calistir(c, "INSERT INTO forum_mesajlari (uye_id, konu, mesaj, tarih) VALUES (?,?,?, now() - (? * interval '1 day'))",
                    idler[i % idler.length], forum[i][0], forum[i][1], forum.length - i);
        }

        // Örnek galeri fotoğrafları: Wikimedia Commons'tan serbest lisanslı fotoğraflar (lisansın istediği atıf açıklamada).
        String[] fotoBasliklari = {"Mezuniyet Töreni", "Kampüs Gezisi", "Bahar Şenliği"};
        String[] fotoAciklamalari = {
                "Kepler havaya! Mezuniyet gününden bir kare.\n"
                        + "Fotoğraf: Thepresido, \"AUN Students in Graduation Gowns\", CC BY-SA 4.0, Wikimedia Commons",
                "Derslerin arasında kampüste bir yürüyüş.\n"
                        + "Fotoğraf: Tokyo538, \"Students walking towards Komaba Campus, University of Tokyo\", CC0, Wikimedia Commons",
                "Bahar şenliğinde kampüs konseri.\n"
                        + "Fotoğraf: Kenneth C. Zirkel, \"Brown University Spring Weekend 2007\", CC BY 4.0, Wikimedia Commons"};
        for (int i = 0; i < fotoBasliklari.length; i++) {
            try {
                byte[] jpg;
                try (java.io.InputStream in = OrnekVeri.class.getResourceAsStream("ornek/galeri" + (i + 1) + ".jpg")) {
                    jpg = in != null ? in.readAllBytes()
                            : Resim.jpeg(Resim.ornekManzara(i * 31 + 7, fotoBasliklari[i]), 0.85f);
                }
                Resim.Islenmis r = Resim.isle(jpg, 1200, 320, false);
                try (PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO fotograflar (uye_id, baslik, aciklama, veri, kucuk, genislik, yukseklik) VALUES (?,?,?,?,?,?,?) RETURNING id")) {
                    ps.setInt(1, idler[0]);
                    ps.setString(2, fotoBasliklari[i]);
                    ps.setString(3, fotoAciklamalari[i]);
                    ps.setBytes(4, r.buyuk());
                    ps.setBytes(5, r.kucuk());
                    ps.setInt(6, r.genislik());
                    ps.setInt(7, r.yukseklik());
                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        int fotoId = rs.getInt(1);
                        Db.calistir(c, "INSERT INTO yorumlar (hedef_tur, hedef_id, uye_id, yorum) VALUES ('foto',?,?,?)",
                                fotoId, idler[3], "Ne güzel günlerdi!");
                    }
                }
            } catch (java.io.IOException e) {
                throw new SQLException(e);
            }
        }

        // Örnek kişilerin profil fotoğrafları (yapay zekâ ile üretilmiş, gerçekte var olmayan yüzler:
        // thispersondoesnotexist.com) ve bu yüzlerden oluşan, herkesin etiketli olduğu bir sınıf kolajı.
        try {
            java.util.List<BufferedImage> yuzler = new java.util.ArrayList<>();
            for (int i = 0; i < idler.length; i++) {
                byte[] veri;
                try (java.io.InputStream in = OrnekVeri.class.getResourceAsStream("ornek/kisi" + (i + 1) + ".jpg")) {
                    if (in == null) continue;
                    veri = in.readAllBytes();
                }
                Resim.Islenmis r = Resim.isle(veri, 800, 240, true);
                Db.calistir(c, "UPDATE uyeler SET foto=?, foto_kucuk=? WHERE id=?", r.buyuk(), r.kucuk(), idler[i]);
                yuzler.add(javax.imageio.ImageIO.read(new java.io.ByteArrayInputStream(veri)));
            }
            if (yuzler.size() == idler.length) sinifKolaji(c, idler, yuzler);
        } catch (java.io.IOException e) {
            throw new SQLException(e);
        }

        String[][] videolar = {
                {"Big Buck Bunny", "aqz-KE-bpKQ"},
                {"Sintel", "eRsGyueVLvQ"},
                {"Tears of Steel", "R6MlUcmOul8"},
        };
        for (String[] v : videolar) {
            Db.calistir(c, "INSERT INTO videolar (uye_id, baslik, youtube_id, aciklama) VALUES (?,?,?,?)",
                    idler[0], v[0], v[1], "Blender Foundation açık kaynak kısa filmi (örnek video).");
        }

        Db.calistir(c, "INSERT INTO yorumlar (hedef_tur, hedef_id, uye_id, yorum) VALUES ('kisi',?,?,?)",
                idler[2], idler[4], "Ayşe, doktora nasıl gidiyor? Başarılar!");
    }

    /** Yüzleri 4x2 ızgarada birleştirip "Sınıf Fotoğrafı" olarak ekler ve herkesi kendi yüzünden etiketler. */
    private static void sinifKolaji(Connection c, int[] idler, java.util.List<BufferedImage> yuzler)
            throws SQLException, java.io.IOException {
        final int G = 1200, Y = 760, BOY = 250, SUTUN = 4;
        final int ARA_X = (G - SUTUN * BOY) / (SUTUN + 1), UST = 110, ARA_Y = 60;
        BufferedImage img = new BufferedImage(G, Y, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = img.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
        g.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING, RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
        g.setPaint(new GradientPaint(0, 0, new Color(0x1f4e79), G, Y, new Color(0x2f6ea5)));
        g.fillRect(0, 0, G, Y);
        g.setColor(Color.WHITE);
        g.setFont(new Font(Font.SANS_SERIF, Font.BOLD, 46));
        String baslik = "Sınıfımız - Mezuniyet Panosu";
        g.drawString(baslik, (G - g.getFontMetrics().stringWidth(baslik)) / 2, 70);

        float[][] kutular = new float[yuzler.size()][];
        for (int i = 0; i < yuzler.size(); i++) {
            int x = ARA_X + (i % SUTUN) * (BOY + ARA_X), y = UST + (i / SUTUN) * (BOY + ARA_Y + 20);
            g.setColor(Color.WHITE);
            g.fillRect(x - 6, y - 6, BOY + 12, BOY + 12);
            BufferedImage yz = yuzler.get(i);
            g.drawImage(yz, x, y, BOY, BOY, null);
            // Etiket kutusu: yüzün bulunduğu orta bölge
            kutular[i] = new float[]{(x + BOY * 0.18f) / G, (y + BOY * 0.12f) / Y, BOY * 0.64f / G, BOY * 0.72f / Y};
        }
        g.dispose();

        Resim.Islenmis r = Resim.isle(Resim.jpeg(img, 0.9f), 1200, 360, false);
        int fotoId;
        try (PreparedStatement ps = Db.hazirla(c,
                "INSERT INTO fotograflar (uye_id, baslik, aciklama, veri, kucuk, genislik, yukseklik) VALUES (?,?,?,?,?,?,?) RETURNING id",
                idler[0], "Sınıf Fotoğrafı",
                "Hepimiz bir arada! Yüzlerin üzerine gelince isimler görünür, tıklayınca kişinin sayfasına gidilir.",
                r.buyuk(), r.kucuk(), r.genislik(), r.yukseklik());
             ResultSet rs = ps.executeQuery()) {
            rs.next();
            fotoId = rs.getInt(1);
        }
        for (int i = 0; i < kutular.length; i++) {
            Db.calistir(c, "INSERT INTO foto_etiketleri (foto_id, kisi_id, x, y, gen, yuk) VALUES (?,?,?,?,?,?)",
                    fotoId, idler[i], kutular[i][0], kutular[i][1], kutular[i][2], kutular[i][3]);
        }
        Db.calistir(c, "INSERT INTO yorumlar (hedef_tur, hedef_id, uye_id, yorum) VALUES ('foto',?,?,?)",
                fotoId, idler[6], "En sevdiğim fotoğraf bu oldu :)");
    }
}
