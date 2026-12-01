<%@ include file="/inc/ortak.jspf" %><%
    // Video ekleme (YouTube bağlantısı) ve video listesi
    String hata = null, baslik = "", link = "", aciklama = "";
    if ("POST".equals(request.getMethod())) {
        if (girisGerekli(girisli, request, response)) return;
        baslik = Util.kirp(request.getParameter("baslik"));
        link = Util.kirp(request.getParameter("link"));
        aciklama = Util.kirp(request.getParameter("aciklama"));
        String ytId = Util.youtubeId(link);
        if (Util.bos(baslik)) hata = "Başlık boş olamaz.";
        else if (ytId == null) hata = "Geçerli bir YouTube bağlantısı giriniz (ör. https://www.youtube.com/watch?v=...).";
        else {
            int yeniId;
            try (Connection c = Db.baglan();
                 PreparedStatement ps = Db.hazirla(c, "INSERT INTO videolar (uye_id, baslik, youtube_id, aciklama) VALUES (?,?,?,?) RETURNING id",
                         uid, baslik, ytId, Util.nullIfBos(aciklama));
                 ResultSet rs = ps.executeQuery()) {
                rs.next();
                yeniId = rs.getInt(1);
            }
            bildir(session, "Video eklendi.");
            response.sendRedirect("video.jsp?id=" + yeniId);
            return;
        }
    }
    String sayfaBasligi = "Videolar", aktif = "videolar";
%><%@ include file="/inc/ust.jspf" %>

<h1>Videolar</h1>
<p class="aciklama">Sınıfımızla ilgili YouTube videoları. İzlemek ve yorum yapmak için videoya tıklayın.</p>

<div class="galeri">
<%
    try (Connection c = Db.baglan();
         PreparedStatement ps = c.prepareStatement(
                 "SELECT v.id, v.baslik, v.youtube_id, v.tarih, (SELECT COUNT(*) FROM yorumlar y WHERE y.hedef_tur='video' AND y.hedef_id=v.id) AS yorum_sayisi "
                         + "FROM videolar v ORDER BY v.tarih DESC, v.id DESC");
         ResultSet rs = ps.executeQuery()) {
        int n = 0;
        while (rs.next()) {
            n++;
%>
    <a class="oge" href="video.jsp?id=<%= rs.getInt("id") %>">
        <div class="video-kucuk"><img src="https://img.youtube.com/vi/<%= Util.h(rs.getString("youtube_id")) %>/hqdefault.jpg" alt="<%= Util.h(rs.getString("baslik")) %>" loading="lazy"></div>
        <div class="ad"><%= Util.h(rs.getString("baslik")) %>
            <small><%= Util.zaman(rs.getTimestamp("tarih"), tz) %> · <%= rs.getInt("yorum_sayisi") %> yorum</small></div>
    </a>
<%
        }
        if (n == 0) out.print("<p>Henüz video eklenmemiş.</p>");
    }
%>
</div>

<h2>Video Ekle</h2>
<% if (hata != null) { %><div class="hata"><%= Util.h(hata) %></div><% } %>
<% if (girisli) { %>
<form class="kart" method="post" action="videolar.jsp">
    <div class="form-tablo">
        <label for="baslik">Başlık</label>
        <input type="text" id="baslik" name="baslik" maxlength="150" required value="<%= Util.h(baslik) %>">
        <label for="link">YouTube Bağlantısı</label>
        <input type="url" id="link" name="link" required placeholder="https://www.youtube.com/watch?v=..." value="<%= Util.h(link) %>">
        <label for="aciklama">Açıklama</label>
        <textarea id="aciklama" name="aciklama" maxlength="1000" rows="2"><%= Util.h(aciklama) %></textarea>
        <div class="tam"><input type="submit" value="Video Ekle"></div>
    </div>
</form>
<% } else { %>
<div class="kart">Video eklemek için <a href="giris.jsp?geri=/videolar.jsp">oturum açın</a>.</div>
<% } %>
<%@ include file="/inc/alt.jspf" %>
