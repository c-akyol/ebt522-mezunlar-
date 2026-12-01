<%@ include file="/inc/ortak.jspf" %><%
    // Kişi / fotoğraf / video sayfalarındaki yorum formunun gönderildiği sayfa (yalnızca POST).
    String geri = request.getParameter("geri");
    if (geri == null || !geri.startsWith("/") || geri.startsWith("//")) geri = "/index.jsp";
    if (!"POST".equals(request.getMethod())) { response.sendRedirect(request.getContextPath() + geri); return; }
    if (girisGerekli(girisli, request, response)) return;

    String tur = request.getParameter("tur");
    int hedef = Util.sayi(request.getParameter("hedef"), -1);
    String yorum = Util.kirp(request.getParameter("yorum"));
    Map<String, String> tablolar = Map.of("kisi", "uyeler", "foto", "fotograflar", "video", "videolar");

    if (!tablolar.containsKey(tur) || Util.bos(yorum)) {
        bildir(session, "Yorum boş olamaz.");
    } else if (yorum.length() > 1000) {
        bildir(session, "Yorum en fazla 1000 karakter olabilir.");
    } else {
        try (Connection c = Db.baglan()) {
            if (Db.sayi(c, "SELECT COUNT(*) FROM " + tablolar.get(tur) + " WHERE id = ?", hedef) == 0) {
                bildir(session, "Yorum yapılacak kayıt bulunamadı.");
            } else {
                Db.calistir(c, "INSERT INTO yorumlar (hedef_tur, hedef_id, uye_id, yorum) VALUES (?,?,?,?)", tur, hedef, uid, yorum);
                bildir(session, "Yorumunuz eklendi.");
            }
        }
    }
    response.sendRedirect(request.getContextPath() + geri);
%>
