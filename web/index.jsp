<%@ include file="/inc/ortak.jspf" %><%
    String sayfaBasligi = "Anasayfa", aktif = "anasayfa";
%><%@ include file="/inc/ust.jspf" %>
<%
    try (Connection c = Db.baglan()) {
        long uyeSay = Db.sayi(c, "SELECT COUNT(*) FROM uyeler");
        long fotoSay = Db.sayi(c, "SELECT COUNT(*) FROM fotograflar");
        long videoSay = Db.sayi(c, "SELECT COUNT(*) FROM videolar");
        long mesajSay = Db.sayi(c, "SELECT COUNT(*) FROM forum_mesajlari");
%>
<section class="karsilama">
    <h1>Sınıfımızın Mezunlar Platformuna Hoş Geldiniz!</h1>
    <p>Okul yıllarımızdan kalan fotoğrafları ve videoları paylaşalım, forumda haberleşelim,
        kim nerede ne yapıyor öğrenelim. Mezun olduk ama bağımızı koparmayalım.</p>
    <% if (!girisli) { %>
        <a class="dugme" href="kayit.jsp">Hemen Kayıt Ol</a>
        <a class="dugme ikincil" href="giris.jsp">Oturum Aç</a>
    <% } else { %>
        <a class="dugme" href="forum.jsp">Foruma Yaz</a>
        <a class="dugme ikincil" href="foto-ekle.jsp">Fotoğraf Ekle</a>
    <% } %>
</section>

<div class="istatistik">
    <div><strong><%= uyeSay %></strong>Kayıtlı Üye</div>
    <div><strong><%= fotoSay %></strong>Fotoğraf</div>
    <div><strong><%= videoSay %></strong>Video</div>
    <div><strong><%= mesajSay %></strong>Forum Mesajı</div>
</div>

<div class="iki-sutun">
    <section class="kart">
        <h2 style="margin-top:0">Forumdaki Son Mesajlar</h2>
        <%
            try (PreparedStatement ps = c.prepareStatement(
                    "SELECT f.konu, f.mesaj, f.tarih, u.id uid, u.ad, u.soyad FROM forum_mesajlari f "
                            + "JOIN uyeler u ON u.id = f.uye_id ORDER BY f.tarih DESC LIMIT 4");
                 ResultSet rs = ps.executeQuery()) {
                boolean bulundu = false;
                while (rs.next()) {
                    bulundu = true;
                    String m = rs.getString("mesaj");
        %>
            <div class="mesaj-ozet">
                <strong><%= Util.h(rs.getString("konu")) %></strong>
                <div><%= Util.h(m.length() > 120 ? m.substring(0, 120) + "…" : m) %></div>
                <div class="ust-bilgi">
                    <a href="kisi.jsp?id=<%= rs.getInt("uid") %>"><%= Util.h(rs.getString("ad") + " " + rs.getString("soyad")) %></a>
                    · <%= Util.zaman(rs.getTimestamp("tarih"), tz) %>
                </div>
            </div>
        <%
                }
                if (!bulundu) out.print("<p>Henüz mesaj yok.</p>");
            }
        %>
        <p><a href="forum.jsp">Tüm mesajlar &raquo;</a></p>
    </section>

    <section class="kart">
        <h2 style="margin-top:0">Aramıza Yeni Katılanlar</h2>
        <div class="galeri kisiler" style="grid-template-columns: repeat(auto-fill, minmax(90px, 1fr)); gap: 10px">
        <%
            try (PreparedStatement ps = c.prepareStatement("SELECT id, ad, soyad FROM uyeler ORDER BY kayit_tarihi DESC, id DESC LIMIT 6");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
        %>
            <a class="oge" href="kisi.jsp?id=<%= rs.getInt("id") %>">
                <img src="resim.jsp?tur=kisi&amp;boy=k&amp;id=<%= rs.getInt("id") %>" alt="<%= Util.h(rs.getString("ad")) %>" width="160" height="160">
                <div class="ad" style="font-size:12px"><%= Util.h(rs.getString("ad")) %></div>
            </a>
        <%
                }
            }
        %>
        </div>
        <h2>Son Fotoğraflar</h2>
        <div class="galeri" style="grid-template-columns: repeat(auto-fill, minmax(130px, 1fr)); gap: 10px">
        <%
            try (PreparedStatement ps = c.prepareStatement("SELECT id, baslik FROM fotograflar ORDER BY tarih DESC LIMIT 3");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
        %>
            <a class="oge" href="fotograf.jsp?id=<%= rs.getInt("id") %>">
                <img src="resim.jsp?tur=foto&amp;boy=k&amp;id=<%= rs.getInt("id") %>" alt="<%= Util.h(rs.getString("baslik")) %>">
            </a>
        <%
                }
            }
        %>
        </div>
    </section>
</div>
<%
    }
%>
<%@ include file="/inc/alt.jspf" %>
