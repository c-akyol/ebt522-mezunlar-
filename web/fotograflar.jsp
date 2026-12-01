<%@ include file="/inc/ortak.jspf" %><%
    String sayfaBasligi = "Fotoğraflar", aktif = "fotograflar";
%><%@ include file="/inc/ust.jspf" %>

<h1>Fotoğraflar</h1>
<p class="aciklama">Okul yıllarımızdan kareler. Büyük halini görmek ve yorum yapmak için fotoğrafa tıklayın.
    <% if (girisli) { %><a class="dugme kucuk" href="foto-ekle.jsp">+ Fotoğraf Ekle</a><% } %></p>

<div class="galeri">
<%
    try (Connection c = Db.baglan();
         PreparedStatement ps = c.prepareStatement(
                 "SELECT f.id, f.baslik, f.tarih, (SELECT COUNT(*) FROM yorumlar y WHERE y.hedef_tur='foto' AND y.hedef_id=f.id) AS yorum_sayisi "
                         + "FROM fotograflar f ORDER BY f.tarih DESC, f.id DESC");
         ResultSet rs = ps.executeQuery()) {
        int n = 0;
        while (rs.next()) {
            n++;
            int id = rs.getInt("id");
%>
    <a class="oge" href="fotograf.jsp?id=<%= id %>">
        <img src="resim.jsp?tur=foto&amp;boy=k&amp;id=<%= id %>" alt="<%= Util.h(rs.getString("baslik")) %>" loading="lazy">
        <div class="ad"><%= Util.h(rs.getString("baslik")) %>
            <small><%= Util.zaman(rs.getTimestamp("tarih"), tz) %> · <%= rs.getInt("yorum_sayisi") %> yorum</small></div>
    </a>
<%
        }
        if (n == 0) out.print("<p>Henüz fotoğraf eklenmemiş.</p>");
    }
%>
</div>
<%@ include file="/inc/alt.jspf" %>
