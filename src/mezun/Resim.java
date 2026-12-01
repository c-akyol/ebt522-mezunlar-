package mezun;

import javax.imageio.IIOImage;
import javax.imageio.ImageIO;
import javax.imageio.ImageWriteParam;
import javax.imageio.ImageWriter;
import javax.imageio.stream.ImageOutputStream;
import java.awt.*;
import java.awt.geom.Ellipse2D;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;

/** Yüklenen resimleri küçültme (thumbnail), JPEG'e çevirme ve varsayılan profil resmi üretme. */
public final class Resim {
    private Resim() {}

    /** İşlenmiş resim: büyük sürüm, küçük sürüm ve büyük sürümün boyutları. */
    public record Islenmis(byte[] buyuk, byte[] kucuk, int genislik, int yukseklik) {}

    static {
        System.setProperty("java.awt.headless", "true");
    }

    /**
     * Yüklenen dosyayı okur; en fazla buyukMax piksele küçültülmüş büyük sürüm ve
     * kucukMax piksellik küçük (thumbnail) sürüm üretir. Resim değilse null döner.
     */
    public static Islenmis isle(byte[] veri, int buyukMax, int kucukMax, boolean kareKucuk) throws IOException {
        BufferedImage img = ImageIO.read(new ByteArrayInputStream(veri));
        if (img == null) return null;
        BufferedImage buyuk = olcekle(img, buyukMax);
        BufferedImage kucuk = kareKucuk ? kareKirp(img, kucukMax) : olcekle(img, kucukMax);
        return new Islenmis(jpeg(buyuk, 0.86f), jpeg(kucuk, 0.82f), buyuk.getWidth(), buyuk.getHeight());
    }

    private static BufferedImage olcekle(BufferedImage img, int max) {
        int w = img.getWidth(), h = img.getHeight();
        double k = Math.min(1.0, (double) max / Math.max(w, h));
        int nw = Math.max(1, (int) Math.round(w * k)), nh = Math.max(1, (int) Math.round(h * k));
        return ciz(img, nw, nh, 0, 0, w, h);
    }

    /** Kişi küçük resimleri için ortadan kare kırpma. */
    private static BufferedImage kareKirp(BufferedImage img, int boyut) {
        int w = img.getWidth(), h = img.getHeight(), k = Math.min(w, h);
        return ciz(img, boyut, boyut, (w - k) / 2, (h - k) / 2, k, k);
    }

    private static BufferedImage ciz(BufferedImage img, int nw, int nh, int sx, int sy, int sw, int sh) {
        BufferedImage out = new BufferedImage(nw, nh, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = out.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
        g.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
        g.setColor(Color.WHITE); // saydam PNG'ler beyaz zemin üzerine
        g.fillRect(0, 0, nw, nh);
        g.drawImage(img, 0, 0, nw, nh, sx, sy, sx + sw, sy + sh, null);
        g.dispose();
        return out;
    }

    public static byte[] jpeg(BufferedImage img, float kalite) throws IOException {
        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        ImageWriter w = ImageIO.getImageWritersByFormatName("jpeg").next();
        try (ImageOutputStream ios = ImageIO.createImageOutputStream(bos)) {
            w.setOutput(ios);
            ImageWriteParam p = w.getDefaultWriteParam();
            p.setCompressionMode(ImageWriteParam.MODE_EXPLICIT);
            p.setCompressionQuality(kalite);
            w.write(null, new IIOImage(img, null, null), p);
        } finally {
            w.dispose();
        }
        return bos.toByteArray();
    }

    private static final Color[] RENKLER = {
            new Color(0x1f6f8b), new Color(0x99a8b2), new Color(0xe6a157), new Color(0x7b4f9d),
            new Color(0x3c8d5a), new Color(0xc0504d), new Color(0x2e5e9e), new Color(0x8a6d3b)
    };

    /** Fotoğraf yüklememiş üyeler için baş harflerden oluşan profil resmi (PNG). */
    public static byte[] avatar(int id, String ad, String soyad, int boyut) throws IOException {
        BufferedImage img = new BufferedImage(boyut, boyut, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = img.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING, RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
        Color renk = RENKLER[Math.floorMod(id, RENKLER.length)];
        g.setColor(renk);
        g.fillRect(0, 0, boyut, boyut);
        g.setColor(renk.brighter());
        g.fill(new Ellipse2D.Double(boyut * 0.25, boyut * 0.18, boyut * 0.5, boyut * 0.5));
        g.fill(new Ellipse2D.Double(boyut * 0.1, boyut * 0.7, boyut * 0.8, boyut * 0.7));
        String bas = (ilk(ad) + ilk(soyad)).toUpperCase(new java.util.Locale("tr"));
        g.setColor(Color.WHITE);
        g.setFont(new Font(Font.SANS_SERIF, Font.BOLD, boyut / 4));
        FontMetrics fm = g.getFontMetrics();
        g.drawString(bas, (boyut - fm.stringWidth(bas)) / 2, (int) (boyut * 0.43) + fm.getAscent() / 3);
        g.dispose();
        return jpeg(img, 0.9f);
    }

    private static String ilk(String s) {
        return s == null || s.isEmpty() ? "" : s.substring(0, 1);
    }

    /** Boş galeri olmasın diye örnek veriler için basit bir manzara resmi çizer. */
    public static BufferedImage ornekManzara(int tohum, String yazi) {
        int w = 1200, h = 800;
        java.util.Random r = new java.util.Random(tohum);
        BufferedImage img = new BufferedImage(w, h, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = img.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        Color gok1 = Color.getHSBColor(0.55f + r.nextFloat() * 0.1f, 0.5f, 0.95f);
        Color gok2 = Color.getHSBColor(0.08f + r.nextFloat() * 0.06f, 0.35f, 1f);
        g.setPaint(new GradientPaint(0, 0, gok1, 0, h * 0.65f, gok2));
        g.fillRect(0, 0, w, h);
        g.setColor(new Color(255, 240, 200));
        int gx = 200 + r.nextInt(800);
        g.fill(new Ellipse2D.Double(gx, 120 + r.nextInt(120), 110, 110));
        for (int kat = 0; kat < 3; kat++) {
            float t = kat / 3f;
            g.setColor(Color.getHSBColor(0.33f - t * 0.1f, 0.45f + t * 0.2f, 0.55f - t * 0.15f));
            Polygon p = new Polygon();
            p.addPoint(0, h);
            int base = (int) (h * (0.55 + kat * 0.12));
            for (int x = 0; x <= w; x += 60) p.addPoint(x, base - r.nextInt(90 - kat * 20));
            p.addPoint(w, h);
            g.fill(p);
        }
        // Mezuniyet kepi
        g.setColor(new Color(30, 30, 40));
        int kx = w - 300, ky = h - 250;
        g.fillPolygon(new int[]{kx, kx + 120, kx + 240, kx + 120}, new int[]{ky, ky - 45, ky, ky + 45}, 4);
        g.fillRect(kx + 60, ky + 10, 120, 60);
        g.setColor(new Color(230, 180, 40));
        g.setStroke(new BasicStroke(5));
        g.drawLine(kx + 120, ky, kx + 205, ky + 80);
        g.setColor(new Color(255, 255, 255, 220));
        g.setFont(new Font(Font.SANS_SERIF, Font.BOLD, 52));
        g.drawString(yazi, 50, h - 60);
        g.dispose();
        return img;
    }
}
