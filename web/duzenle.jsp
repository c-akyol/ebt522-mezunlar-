<%@ include file="/inc/ortak.jspf" %><%
    // Forum mesajı veya yorum düzenleme. Admin her mesajı, üye kendi mesajını düzenleyebilir.
    if (girisGerekli(girisli, request, response)) return;

    String tur = request.getParameter("tur");
    int id = Util.sayi(request.getParameter("id"), -1);
    boolean forum = "forum".equals(tur);
    if (!forum && !"yorum".equals(tur)) { response.sendError(404); return; }

    String konu = null, metin = null, yazar = null, geri = forum ? "forum.jsp" : "index.jsp";
    int sahip = -1;
    String hata = null;

    try (Connection c = Db.baglan()) {
        String sql = forum
                ? "SELECT f.uye_id, f.konu, f.mesaj AS metin, u.ad || ' ' || u.soyad AS yazar FROM forum_mesajlari f JOIN uyeler u ON u.id=f.uye_id WHERE f.id=?"
                : "SELECT y.uye_id, y.hedef_tur, y.hedef_id, y.yorum AS metin, u.ad || ' ' || u.soyad AS yazar FROM yorumlar y JOIN uyeler u ON u.id=y.uye_id WHERE y.id=?";
        try (PreparedStatement ps = Db.hazirla(c, sql, id); ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) { bildir(session, "Mesaj bulunamadı."); response.sendRedirect(geri); return; }
            sahip = rs.getInt("uye_id");
            metin = rs.getString("metin");
            yazar = rs.getString("yazar");
            if (forum) konu = rs.getString("konu");
            else {
                String ht = rs.getString("hedef_tur");
                geri = ("kisi".equals(ht) ? "kisi.jsp" : "foto".equals(ht) ? "fotograf.jsp" : "video.jsp") + "?id=" + rs.getInt("hedef_id");
            }
        }
        if (!admin && sahip != uid) {
            bildir(session, "Bu mesajı düzenleme yetkiniz yok.");
            response.sendRedirect(geri);
            return;
        }
        if ("POST".equals(request.getMethod())) {
            String yeniMetin = Util.kirp(request.getParameter("metin"));
            String yeniKonu = Util.kirp(request.getParameter("konu"));
            if (Util.bos(yeniMetin) || (forum && Util.bos(yeniKonu))) {
                hata = "Alanlar boş bırakılamaz.";
                metin = yeniMetin; konu = yeniKonu;
            } else {
                if (forum) Db.calistir(c, "UPDATE forum_mesajlari SET konu=?, mesaj=?, duzenlenme=now() WHERE id=?", yeniKonu, yeniMetin, id);
                else Db.calistir(c, "UPDATE yorumlar SET yorum=?, duzenlenme=now() WHERE id=?", yeniMetin, id);
                bildir(session, "Mesaj güncellendi.");
                response.sendRedirect(geri);
                return;
            }
        }
    }
    String sayfaBasligi = forum ? "Forum Mesajını Düzenle" : "Yorumu Düzenle", aktif = forum ? "forum" : "";
%><%@ include file="/inc/ust.jspf" %>
<h1><%= sayfaBasligi %></h1>
<p class="aciklama">Yazan: <strong><%= Util.h(yazar) %></strong><%= admin && sahip != uid ? " (yönetici olarak düzenliyorsunuz)" : "" %></p>
<% if (hata != null) { %><div class="hata"><%= hata %></div><% } %>
<form class="kart" method="post" action="duzenle.jsp">
    <input type="hidden" name="tur" value="<%= Util.h(tur) %>">
    <input type="hidden" name="id" value="<%= id %>">
    <div class="form-tablo">
        <% if (forum) { %>
        <label for="konu">Konu</label>
        <input type="text" id="konu" name="konu" maxlength="150" required value="<%= Util.h(konu) %>">
        <% } %>
        <label for="metin"><%= forum ? "Mesaj" : "Yorum" %></label>
        <textarea id="metin" name="metin" maxlength="<%= forum ? 3000 : 1000 %>" rows="6" required><%= Util.h(metin) %></textarea>
        <div class="tam">
            <input type="submit" value="Kaydet">
            <a class="dugme ikincil" href="<%= geri %>">Vazgeç</a>
        </div>
    </div>
</form>
<%@ include file="/inc/alt.jspf" %>
