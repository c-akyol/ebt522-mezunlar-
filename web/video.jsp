<%@ include file="/inc/ortak.jspf" %><%
    int videoId = Util.sayi(request.getParameter("id"), -1);
    String baslik, ytId, aciklama, ekleyen;
    Integer sahipId;
    Timestamp tarih;
    try (Connection c = Db.baglan()) {
        try (PreparedStatement ps = Db.hazirla(c,
                "SELECT v.*, u.ad || ' ' || u.soyad AS ekleyen FROM videolar v LEFT JOIN uyeler u ON u.id = v.uye_id WHERE v.id = ?", videoId);
             ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) { response.sendError(404); return; }
            baslik = rs.getString("baslik");
            ytId = rs.getString("youtube_id");
            aciklama = rs.getString("aciklama");
            sahipId = (Integer) rs.getObject("uye_id");
            tarih = rs.getTimestamp("tarih");
            ekleyen = rs.getString("ekleyen");
        }
        // Videoyu silme (admin veya ekleyen)
        if ("POST".equals(request.getMethod()) && "videoSil".equals(request.getParameter("islem"))) {
            if (girisGerekli(girisli, request, response)) return;
            if (admin || (sahipId != null && sahipId.intValue() == uid)) {
                Db.calistir(c, "DELETE FROM yorumlar WHERE hedef_tur='video' AND hedef_id=?", videoId);
                Db.calistir(c, "DELETE FROM videolar WHERE id=?", videoId);
                bildir(session, "Video silindi.");
                response.sendRedirect("videolar.jsp");
            } else {
                response.sendRedirect("video.jsp?id=" + videoId);
            }
            return;
        }
    }
    String sayfaBasligi = baslik, aktif = "videolar";
%><%@ include file="/inc/ust.jspf" %>

<p><a href="videolar.jsp">&laquo; Tüm videolar</a></p>
<h1><%= Util.h(baslik) %></h1>
<p class="aciklama">Ekleyen: <%= ekleyen != null ? "<a href=\"kisi.jsp?id=" + sahipId + "\">" + Util.h(ekleyen) + "</a>" : "silinmiş üye" %>
    · <%= Util.zaman(tarih, tz) %></p>

<%-- YouTube videosunu gömme ve otomatik oynatma (tarayıcılar sesli otomatik oynatmaya izin vermediği için mute=1) --%>
<div class="video-cerceve">
    <iframe src="https://www.youtube.com/embed/<%= Util.h(ytId) %>?autoplay=1&amp;mute=1&amp;rel=0"
            title="<%= Util.h(baslik) %>"
            allow="autoplay; encrypted-media; picture-in-picture; fullscreen" allowfullscreen></iframe>
</div>
<p class="ipucu">Video sayfa açılınca otomatik başlar; tarayıcı kuralları gereği sessiz başlar, sesi açmak için videodaki hoparlör simgesine tıklayın.</p>

<% if (aciklama != null) { %><p><%= Util.metin(aciklama) %></p><% } %>

<% if (admin || (girisli && sahipId != null && sahipId.intValue() == uid)) { %>
<form method="post" action="video.jsp" data-onay="Video ve tüm yorumları silinsin mi?">
    <input type="hidden" name="id" value="<%= videoId %>"><input type="hidden" name="islem" value="videoSil">
    <button class="tehlike">Videoyu Sil</button>
</form>
<% } %>

<%
    String yorumTur = "video";
    int yorumHedef = videoId;
    String yorumGeri = "/video.jsp?id=" + videoId;
%><%@ include file="/inc/yorumlar.jspf" %>
<%@ include file="/inc/alt.jspf" %>
