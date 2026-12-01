<%@ page trimDirectiveWhitespaces="true" import="mezun.*, java.sql.*" %><%
    /*
     * Veritabanında (BYTEA) saklanan resimleri tarayıcıya gönderir.
     *   resim.jsp?tur=kisi&id=3&boy=k   -> kişinin küçük resmi (fotoğrafı yoksa baş harflerden üretilir)
     *   resim.jsp?tur=foto&id=5&boy=b   -> fotoğrafın büyük hali
     */
    String tur = request.getParameter("tur");
    int id = Util.sayi(request.getParameter("id"), -1);
    boolean kucuk = "k".equals(request.getParameter("boy"));
    byte[] veri = null;

    try (Connection c = Db.baglan()) {
        if ("kisi".equals(tur)) {
            try (PreparedStatement ps = Db.hazirla(c, "SELECT ad, soyad, " + (kucuk ? "foto_kucuk" : "foto") + " AS r FROM uyeler WHERE id=?", id);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    veri = rs.getBytes("r");
                    if (veri == null) veri = Resim.avatar(id, rs.getString("ad"), rs.getString("soyad"), kucuk ? 240 : 600);
                }
            }
        } else if ("foto".equals(tur)) {
            try (PreparedStatement ps = Db.hazirla(c, "SELECT " + (kucuk ? "kucuk" : "veri") + " FROM fotograflar WHERE id=?", id);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) veri = rs.getBytes(1);
            }
        }
    }

    if (veri == null) {
        response.sendError(404);
        return;
    }
    response.reset();
    response.setContentType("image/jpeg");
    response.setContentLength(veri.length);
    response.setHeader("Cache-Control", "private, max-age=300");
    java.io.OutputStream os = response.getOutputStream();
    os.write(veri);
    os.flush();
%>
