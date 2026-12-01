<%@ include file="/inc/ortak.jspf" %><%
    int kisiId = Util.sayi(request.getParameter("id"), -1);
    Map<String, Object> k = new LinkedHashMap<>();
    try (Connection c = Db.baglan();
         PreparedStatement ps = Db.hazirla(c, "SELECT * FROM uyeler WHERE id = ?", kisiId);
         ResultSet rs = ps.executeQuery()) {
        if (!rs.next()) { response.sendError(404); return; }
        for (String a : new String[]{"ad", "soyad", "eposta", "cinsiyet", "sehir", "hobiler", "adres", "telefon", "okul",
                "is_bilgisi", "web", "facebook", "twitter", "hakkinda", "rol"}) k.put(a, rs.getString(a));
        k.put("dogum_tarihi", rs.getDate("dogum_tarihi"));
        k.put("mezuniyet_yili", rs.getObject("mezuniyet_yili"));
        k.put("kayit_tarihi", rs.getTimestamp("kayit_tarihi"));
    }
    String adSoyad = k.get("ad") + " " + k.get("soyad");
    String sayfaBasligi = adSoyad, aktif = "kisiler";
%><%@ include file="/inc/ust.jspf" %>

<p><a href="kisiler.jsp">&laquo; Tüm kişiler</a></p>
<div class="profil">
    <div class="profil-resim">
        <img src="resim.jsp?tur=kisi&amp;boy=b&amp;id=<%= kisiId %>" alt="<%= Util.h(adSoyad) %>" width="600" height="600">
        <% if (girisli && uid == kisiId) { %>
        <p><a class="dugme" href="kayit.jsp?duzenle=1">Profilimi Düzenle</a></p>
        <% } %>
    </div>
    <div>
        <h1><%= Util.h(adSoyad) %> <% if ("admin".equals(k.get("rol"))) { %><span class="rozet">Admin</span><% } %></h1>
        <% if (k.get("hakkinda") != null) { %><p><%= Util.metin((String) k.get("hakkinda")) %></p><% } %>
        <table class="liste bilgi-tablo">
            <tr><th>Şehir</th><td><%= Util.h(k.get("sehir")) %></td></tr>
            <tr><th>Şimdiki Okulu</th><td><%= Util.h(k.get("okul")) %></td></tr>
            <tr><th>İşi</th><td><%= Util.h(k.get("is_bilgisi")) %></td></tr>
            <tr><th>Mezuniyet Yılı</th><td><%= Util.h(k.get("mezuniyet_yili")) %></td></tr>
            <tr><th>Cinsiyet</th><td><%= Util.h(k.get("cinsiyet")) %></td></tr>
            <tr><th>Doğum Tarihi</th><td><%= Util.tarih((java.sql.Date) k.get("dogum_tarihi")) %></td></tr>
            <tr><th>Hobiler</th><td><%= Util.h(k.get("hobiler") == null ? "" : ((String) k.get("hobiler")).replace(",", ", ")) %></td></tr>
            <tr><th>E-posta</th><td><a href="mailto:<%= Util.h(k.get("eposta")) %>"><%= Util.h(k.get("eposta")) %></a></td></tr>
            <% if (k.get("web") != null) { %>
            <tr><th>Web</th><td><a href="<%= Util.h(k.get("web")) %>" target="_blank" rel="noopener"><%= Util.h(k.get("web")) %></a></td></tr>
            <% } %>
            <tr><th>Üyelik Tarihi</th><td><%= Util.zaman((Timestamp) k.get("kayit_tarihi"), tz) %></td></tr>
        </table>

        <%
            // Bu kişinin etiketlendiği fotoğraflar
            try (Connection c = Db.baglan();
                 PreparedStatement ps = Db.hazirla(c, "SELECT DISTINCT f.id, f.baslik FROM foto_etiketleri e JOIN fotograflar f ON f.id = e.foto_id WHERE e.kisi_id = ? ORDER BY f.id DESC", kisiId);
                 ResultSet rs = ps.executeQuery()) {
                boolean ilk = true;
                while (rs.next()) {
                    if (ilk) { out.print("<h2>Etiketlendiği Fotoğraflar</h2><div class=\"galeri\" style=\"grid-template-columns: repeat(auto-fill, minmax(120px, 1fr))\">"); ilk = false; }
        %>
            <a class="oge" href="fotograf.jsp?id=<%= rs.getInt("id") %>"><img src="resim.jsp?tur=foto&amp;boy=k&amp;id=<%= rs.getInt("id") %>" alt="<%= Util.h(rs.getString("baslik")) %>"></a>
        <%
                }
                if (!ilk) out.print("</div>");
            }
        %>
    </div>
</div>

<%
    String yorumTur = "kisi";
    int yorumHedef = kisiId;
    String yorumGeri = "/kisi.jsp?id=" + kisiId;
%><%@ include file="/inc/yorumlar.jspf" %>
<%@ include file="/inc/alt.jspf" %>
