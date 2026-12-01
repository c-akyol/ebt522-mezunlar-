<%@ include file="/inc/ortak.jspf" %><%
    // Forum mesajı veya yorum silme. Admin her mesajı, üye yalnızca kendi mesajını silebilir.
    String geri = request.getParameter("geri");
    if (geri == null || !geri.startsWith("/") || geri.startsWith("//")) geri = "/index.jsp";
    if (!"POST".equals(request.getMethod())) { response.sendRedirect(request.getContextPath() + geri); return; }
    if (girisGerekli(girisli, request, response)) return;

    String tur = request.getParameter("tur");
    int id = Util.sayi(request.getParameter("id"), -1);
    String tablo = "forum".equals(tur) ? "forum_mesajlari" : "yorum".equals(tur) ? "yorumlar" : null;

    if (tablo != null) {
        try (Connection c = Db.baglan()) {
            int n = admin
                    ? Db.calistir(c, "DELETE FROM " + tablo + " WHERE id = ?", id)
                    : Db.calistir(c, "DELETE FROM " + tablo + " WHERE id = ? AND uye_id = ?", id, uid);
            bildir(session, n > 0 ? "Mesaj silindi." : "Bu mesajı silme yetkiniz yok.");
        }
    }
    response.sendRedirect(request.getContextPath() + geri);
%>
