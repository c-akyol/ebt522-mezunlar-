-- EBT 522 Mezunlar Platformu - veritabanı şeması (PostgreSQL)
-- Uygulama ilk bağlantıda bu dosyayı çalıştırır; tablolar zaten varsa dokunulmaz.

CREATE TABLE IF NOT EXISTS uyeler (
    id              SERIAL PRIMARY KEY,
    ad              VARCHAR(50)  NOT NULL,
    soyad           VARCHAR(50)  NOT NULL,
    eposta          VARCHAR(120) NOT NULL UNIQUE,
    sifre_hash      VARCHAR(200) NOT NULL,
    cinsiyet        VARCHAR(10),
    dogum_tarihi    DATE,
    sehir           VARCHAR(40),
    hobiler         VARCHAR(300),
    adres           VARCHAR(300),
    telefon         VARCHAR(30),
    okul            VARCHAR(150),
    is_bilgisi      VARCHAR(150),
    mezuniyet_yili  INTEGER,
    web             VARCHAR(200),
    facebook        VARCHAR(100),
    twitter         VARCHAR(100),
    hakkinda        TEXT,
    bulten          BOOLEAN NOT NULL DEFAULT FALSE,
    foto            BYTEA,
    foto_kucuk      BYTEA,
    rol             VARCHAR(10)  NOT NULL DEFAULT 'uye',
    kayit_tarihi    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS forum_mesajlari (
    id      SERIAL PRIMARY KEY,
    uye_id  INTEGER NOT NULL REFERENCES uyeler(id) ON DELETE CASCADE,
    konu    VARCHAR(150) NOT NULL,
    mesaj   TEXT NOT NULL,
    tarih   TIMESTAMPTZ NOT NULL DEFAULT now(),
    duzenlenme TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS fotograflar (
    id        SERIAL PRIMARY KEY,
    uye_id    INTEGER REFERENCES uyeler(id) ON DELETE SET NULL,
    baslik    VARCHAR(150) NOT NULL,
    aciklama  TEXT,
    veri      BYTEA NOT NULL,
    kucuk     BYTEA NOT NULL,
    genislik  INTEGER NOT NULL,
    yukseklik INTEGER NOT NULL,
    tarih     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Fotoğraf üzerindeki kişi etiketleri (koordinatlar 0..1 arası oran olarak saklanır)
CREATE TABLE IF NOT EXISTS foto_etiketleri (
    id       SERIAL PRIMARY KEY,
    foto_id  INTEGER NOT NULL REFERENCES fotograflar(id) ON DELETE CASCADE,
    kisi_id  INTEGER NOT NULL REFERENCES uyeler(id) ON DELETE CASCADE,
    x REAL NOT NULL, y REAL NOT NULL, gen REAL NOT NULL, yuk REAL NOT NULL
);

CREATE TABLE IF NOT EXISTS videolar (
    id         SERIAL PRIMARY KEY,
    uye_id     INTEGER REFERENCES uyeler(id) ON DELETE SET NULL,
    baslik     VARCHAR(150) NOT NULL,
    youtube_id VARCHAR(20) NOT NULL,
    aciklama   TEXT,
    tarih      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Kişi, fotoğraf ve video sayfalarındaki yorumlar tek tabloda tutulur.
-- hedef_tur: 'kisi' | 'foto' | 'video'
CREATE TABLE IF NOT EXISTS yorumlar (
    id        SERIAL PRIMARY KEY,
    hedef_tur VARCHAR(10) NOT NULL,
    hedef_id  INTEGER NOT NULL,
    uye_id    INTEGER NOT NULL REFERENCES uyeler(id) ON DELETE CASCADE,
    yorum     TEXT NOT NULL,
    tarih     TIMESTAMPTZ NOT NULL DEFAULT now(),
    duzenlenme TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS yorumlar_hedef ON yorumlar (hedef_tur, hedef_id);
CREATE INDEX IF NOT EXISTS forum_tarih ON forum_mesajlari (tarih DESC);
