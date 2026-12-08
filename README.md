# Sınıfımız – Mezunlar Platformu (EBT 522 Yıl İçi Proje)

JSP + Java + PostgreSQL ile yazılmış sınıf/mezunlar sosyal paylaşım sitesi.
Destek dilleri: HTML, CSS, JavaScript.

## Sayfalar ve ödevdeki karşılıkları

| Ödev maddesi | Dosya | Notlar |
|---|---|---|
| Anasayfa | `index.jsp` | İstatistikler, son forum mesajları, yeni üyeler, son fotoğraflar |
| Kişi Kayıt | `kayit.jsp` | text, email, password, **radio** (cinsiyet), **checkbox** (hobiler, bülten, koşullar), **select/combobox** (81 il), date, tel, url, number, textarea, **file** (profil fotoğrafı), hidden, submit, reset. Aynı form `?duzenle=1` ile profil düzenlemede kullanılır |
| Oturum açma | `giris.jsp`, `cikis.jsp` | PBKDF2 ile tuzlanmış şifre, “beni hatırla” |
| Forum | `forum.jsp` | Mesaj ekleme + altta tarih/saatli tablo. **Sayfalama**: `forum.jsp?sayfa=2` (QueryString) – ekstra puan |
| Kişiler (Anasayfası) | `kisiler.jsp` | Thumbnail + isim + link, arama (`?ara=`) |
| Kişi Sayfası | `kisi.jsp` | Büyük resim, bilgiler, etiketlendiği fotoğraflar, yorum textarea + tarih/saat/yorumcu tablosu |
| Fotoğraflar (Anasayfası) | `fotograflar.jsp`, `foto-ekle.jsp` | Thumbnail’ler, büyük resme link, fotoğraf yükleme |
| Fotoğraf Sayfası | `fotograf.jsp` | Büyük fotoğraf + yorumlar. **Bölgesel link**: `<map>/<area shape="rect" coords="...">` ile etiketlenen kişinin sayfasına link – ekstra puan. Etiketleme fareyle alan seçerek yapılır |
| Videolar (Anasayfası) | `videolar.jsp` | YouTube thumbnail’leri, video ekleme (YouTube linki) |
| Video Sayfası | `video.jsp` | YouTube gömme + otomatik oynatma (`autoplay=1&mute=1`), yorumlar |
| Kim, Nerede, Ne Yapıyor? | `kim-nerede.jsp` | Ad, soyad, adres, telefon, okul, iş, e-posta, web, Facebook, X/Twitter… Sütuna göre sıralama |
| Harita (20 puan) | `harita.jsp` | KGM turistik haritası. Pan/zoom **JSP ile**: `harita.jsp?x=..&y=..&z=..`; JSP, `overflow:hidden` pencere DIV’i içindeki harita DIV’inin boyutunu ve konumunu stil olarak hesaplar. JS sadece ek kolaylık (sürükleme, çift tık, mini harita) |
| Tarih saat düzeltme | `Util.zaman()`, `js/site.js` | Saatler veritabanında UTC (`TIMESTAMPTZ`) tutulur; tarayıcının saat dilimi `tz` çerezine yazılır ve JSP saatleri o dilime çevirir |
| Profiller ve yetki | `admin.jsp`, `duzenle.jsp`, `sil.jsp` | Normal üye / Admin. Admin: her mesajı ve yorumu düzenler/siler, üyeleri siler, admin atar/adminliği alır |

Ortak parçalar: `inc/ortak.jspf` (oturum, saat dilimi), `inc/ust.jspf` – `inc/alt.jspf` (menü, alt bilgi),
`inc/yorumlar.jspf` (kişi/fotoğraf/video yorum bölümü). Java sınıfları `src/mezun/`: `Db` (bağlantı + tablo kurulumu),
`Util` (HTML kaçışı, tarih, şifre, YouTube), `Resim` (thumbnail üretme), `OrnekVeri` (ilk açılış verileri).
Tablolar `src/mezun/schema.sql` dosyasındadır ve ilk bağlantıda otomatik oluşturulur.

## Deneme hesapları (ilk açılışta otomatik oluşur)

- **Admin:** `admin@mezunlar.com` / `admin123`
- **Normal kullanıcı:** `uye@mezunlar.com` / `uye123`

> Yayına aldıktan sonra admin şifresini değiştirmeniz önerilir (Profilim → şifre alanları).

## Bilgisayarda çalıştırma

Araçlar (JDK 21, Tomcat 10.1, PostgreSQL 17) `~/ebt522-tools` klasöründedir.

```sh
./calistir.sh       # PostgreSQL + Tomcat'i başlatır → http://localhost:8080/
./calistir.sh dur   # durdurur
```

## İnternette yayınlama (ücretsiz)

JSP çalıştıran ücretsiz paylaşımlı hosting neredeyse kalmadığı için önerilen yol:
**Render.com** (ücretsiz Docker web servisi) + **Neon.tech** (ücretsiz PostgreSQL).

1. **Veritabanı – Neon:** neon.tech'te ücretsiz hesap açın → yeni proje oluşturun →
   *Connection string*'i kopyalayın (`postgresql://kullanici:sifre@...neon.tech/neondb?sslmode=require`).
2. **Kod – GitHub:** Bu klasörü GitHub'da yeni bir depoya yükleyin (`build/` ve `ROOT.war` gerekmez).
3. **Sunucu – Render:** render.com → *New → Web Service* → GitHub deposunu seçin.
   - Runtime: **Docker** (Dockerfile otomatik bulunur), Instance type: **Free**
   - *Environment Variables*: `DATABASE_URL` = Neon'dan kopyaladığınız adres
4. Kurulum bitince Render size `https://<ad>.onrender.com` adresini verir; tablolar ve örnek veriler ilk açılışta oluşur.

**Canlı adres:** https://www.cemilakyol.com/ (Natro alan adı → Cloudflare DNS → Render)

Not: Render'ın ücretsiz servisi 15 dk boş kalınca uyur; ilk açılış ~1 dk sürebilir. Hocaya göndermeden önce siteyi bir kez açın.
Resimler veritabanında (BYTEA) tutulduğu için sunucu yeniden başlasa da kaybolmaz.

## SABİS teslimi

`Cemil_Akyol_E265013005.txt` dosyasına adınızı, soyadınızı ve site adresini yazıp yükleyin.
Hocaya Not kısmına deneme hesaplarını (yukarıdaki admin ve normal kullanıcı) yazın.
