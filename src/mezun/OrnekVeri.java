package mezun;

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

        String[] fotoBasliklari = {"Mezuniyet Töreni", "Kampüs Gezisi", "Bahar Şenliği"};
        for (int i = 0; i < fotoBasliklari.length; i++) {
            try {
                byte[] jpg = Resim.jpeg(Resim.ornekManzara(i * 31 + 7, fotoBasliklari[i]), 0.85f);
                Resim.Islenmis r = Resim.isle(jpg, 1200, 320, false);
                try (PreparedStatement ps = c.prepareStatement(
                        "INSERT INTO fotograflar (uye_id, baslik, aciklama, veri, kucuk, genislik, yukseklik) VALUES (?,?,?,?,?,?,?) RETURNING id")) {
                    ps.setInt(1, idler[0]);
                    ps.setString(2, fotoBasliklari[i]);
                    ps.setString(3, "Örnek fotoğraf - kendi fotoğraflarınızı \"Fotoğraf Ekle\" sayfasından yükleyebilirsiniz.");
                    ps.setBytes(4, r.buyuk());
                    ps.setBytes(5, r.kucuk());
                    ps.setInt(6, r.genislik());
                    ps.setInt(7, r.yukseklik());
                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        int fotoId = rs.getInt(1);
                        if (i == 0) { // örnek etiket
                            Db.calistir(c, "INSERT INTO foto_etiketleri (foto_id, kisi_id, x, y, gen, yuk) VALUES (?,?,?,?,?,?)",
                                    fotoId, idler[2], 0.72f, 0.58f, 0.22f, 0.3f);
                        }
                        Db.calistir(c, "INSERT INTO yorumlar (hedef_tur, hedef_id, uye_id, yorum) VALUES ('foto',?,?,?)",
                                fotoId, idler[3], "Ne güzel günlerdi!");
                    }
                }
            } catch (java.io.IOException e) {
                throw new SQLException(e);
            }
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
}
