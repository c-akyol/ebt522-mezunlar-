<%@ include file="/inc/ortak.jspf" %><%
    // Yönetim paneli: yalnızca admin. Üye silme, admin yapma / adminliği alma, son mesajları yönetme.
    if (girisGerekli(girisli, request, response)) return;
    if (!admin) {
        bildir(session, "Bu sayfaya yalnızca yöneticiler erişebilir.");
        response.sendRedirect("index.jsp");
        return;
    }
    if ("POST".equals(request.getMethod())) {
        String islem = request.getParameter("islem");
        int hedef = Util.sayi(request.getParameter("uye"), -1);
        try (Connection c = Db.baglan()) {
            if (hedef == uid) {
                bildir(session, "Kendi hesabınız üzerinde bu işlemi yapamazsınız.");
            } else if ("sil".equals(islem)) {
                // Üyenin yazdığı forum mesajları ve yorumlar ON DELETE CASCADE ile silinir;
                // üyeye yazılmış yorumları da temizle.
                Db.calistir(c, "DELETE FROM yorumlar WHERE hedef_tur='kisi' AND hedef_id=?", hedef);
                int n = Db.calistir(c, "DELETE FROM uyeler WHERE id=?", hedef);
                bildir(session, n > 0 ? "Üye ve tüm mesajları silindi." : "Üye bulunamadı.");
            } else if ("adminYap".equals(islem)) {
                Db.calistir(c, "UPDATE uyeler SET rol='admin' WHERE id=?", hedef);
                bildir(session, "Üye admin olarak atandı.");
            } else if ("adminAl".equals(islem)) {
                Db.calistir(c, "UPDATE uyeler SET rol='uye' WHERE id=?", hedef);
                bildir(session, "Üyenin admin yetkisi kaldırıldı.");
            }
        }
        response.sendRedirect("admin.jsp");
        return;
    }
    String sayfaBasligi = "Yönetim Paneli", aktif = "admin";
%><%@ include file="/inc/ust.jspf" %>

<h1>Yönetim Paneli</h1>
<p class="aciklama">Üyeleri silebilir, admin olarak atayabilir veya forum/yorum mesajlarını düzenleyip silebilirsiniz.</p>

<h2>Üyeler</h2>
<div class="tablo-kutu">
<table class="liste">
    <thead><tr><th>#</th><th>Ad Soyad</th><th>E-posta</th><th>Rol</th><th>Kayıt</th><th>Mesaj</th><th>İşlemler</th></tr></thead>
    <tbody>
<%
    try (Connection c = Db.baglan()) {
        try (PreparedStatement ps = c.prepareStatement(
                "SELECT u.id, u.ad, u.soyad, u.eposta, u.rol, u.kayit_tarihi, "
                        + "(SELECT COUNT(*) FROM forum_mesajlari f WHERE f.uye_id=u.id) + (SELECT COUNT(*) FROM yorumlar y WHERE y.uye_id=u.id) AS mesaj "
                        + "FROM uyeler u ORDER BY u.id");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int id = rs.getInt("id");
                boolean hAdmin = "admin".equals(rs.getString("rol"));
%>
    <tr>
        <td><%= id %></td>
        <td><a href="kisi.jsp?id=<%= id %>"><%= Util.h(rs.getString("ad") + " " + rs.getString("soyad")) %></a></td>
        <td><%= Util.h(rs.getString("eposta")) %></td>
        <td><%= hAdmin ? "<span class=\"rozet\">Admin</span>" : "Üye" %></td>
        <td class="tarih"><%= Util.zaman(rs.getTimestamp("kayit_tarihi"), tz) %></td>
        <td><%= rs.getLong("mesaj") %></td>
        <td class="tarih">
            <% if (id == uid) { %>(siz)<% } else { %>
            <form class="satir-ici" method="post" action="admin.jsp">
                <input type="hidden" name="uye" value="<%= id %>">
                <input type="hidden" name="islem" value="<%= hAdmin ? "adminAl" : "adminYap" %>">
                <button class="link-dugme"><%= hAdmin ? "Adminliği Al" : "Admin Yap" %></button>
            </form> |
            <form class="satir-ici" method="post" action="admin.jsp" data-onay="Bu üye ve tüm mesajları kalıcı olarak silinsin mi?">
                <input type="hidden" name="uye" value="<%= id %>"><input type="hidden" name="islem" value="sil">
                <button class="link-dugme tehlike">Sil</button>
            </form>
            <% } %>
        </td>
    </tr>
<%
            }
        }
%>
    </tbody>
</table>
</div>

<h2>Son Yorumlar</h2>
<div class="tablo-kutu">
<table class="liste">
    <thead><tr><th>Tarih / Saat</th><th>Yorumcu</th><th>Nerede</th><th>Yorum</th><th>İşlem</th></tr></thead>
    <tbody>
<%
        try (PreparedStatement ps = c.prepareStatement(
                "SELECT y.id, y.hedef_tur, y.hedef_id, y.yorum, y.tarih, u.ad || ' ' || u.soyad AS ad FROM yorumlar y "
                        + "JOIN uyeler u ON u.id=y.uye_id ORDER BY y.tarih DESC LIMIT 15");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String ht = rs.getString("hedef_tur");
                String sayfa = ("kisi".equals(ht) ? "kisi.jsp" : "foto".equals(ht) ? "fotograf.jsp" : "video.jsp") + "?id=" + rs.getInt("hedef_id");
                String turAd = "kisi".equals(ht) ? "Kişi sayfası" : "foto".equals(ht) ? "Fotoğraf" : "Video";
%>
    <tr>
        <td class="tarih"><%= Util.zaman(rs.getTimestamp("tarih"), tz) %></td>
        <td><%= Util.h(rs.getString("ad")) %></td>
        <td><a href="<%= sayfa %>"><%= turAd %> #<%= rs.getInt("hedef_id") %></a></td>
        <td><%= Util.metin(rs.getString("yorum")) %></td>
        <td class="tarih">
            <a href="duzenle.jsp?tur=yorum&amp;id=<%= rs.getInt("id") %>">Düzenle</a> |
            <form class="satir-ici" method="post" action="sil.jsp" data-onay="Bu yorum silinsin mi?">
                <input type="hidden" name="tur" value="yorum"><input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                <input type="hidden" name="geri" value="/admin.jsp"><button class="link-dugme tehlike">Sil</button>
            </form>
        </td>
    </tr>
<%
            }
        }
    }
%>
    </tbody>
</table>
</div>
<p>Forum mesajlarını <a href="forum.jsp">forum sayfasından</a> düzenleyip silebilirsiniz.</p>
<%@ include file="/inc/alt.jspf" %>
