<%@ include file="/inc/ortak.jspf" %><%
    final int SAYFA_BOYU = 10;
    List<String> hatalar = new ArrayList<>();
    String konu = "", mesaj = "";

    // Foruma mesaj ekleme
    if ("POST".equals(request.getMethod())) {
        if (girisGerekli(girisli, request, response)) return;
        konu = Util.kirp(request.getParameter("konu"));
        mesaj = Util.kirp(request.getParameter("mesaj"));
        if (Util.bos(konu)) hatalar.add("Konu boş olamaz.");
        if (Util.bos(mesaj)) hatalar.add("Mesaj boş olamaz.");
        if (konu != null && konu.length() > 150) hatalar.add("Konu en fazla 150 karakter olabilir.");
        if (mesaj != null && mesaj.length() > 3000) hatalar.add("Mesaj en fazla 3000 karakter olabilir.");
        if (hatalar.isEmpty()) {
            try (Connection c = Db.baglan()) {
                Db.calistir(c, "INSERT INTO forum_mesajlari (uye_id, konu, mesaj) VALUES (?,?,?)", uid, konu, mesaj);
            }
            bildir(session, "Mesajınız foruma eklendi.");
            response.sendRedirect("forum.jsp");   // POST-Redirect-GET: sayfa yenilenince mesaj tekrar gönderilmesin
            return;
        }
    }

    // Sayfalama: forum.jsp?sayfa=2  (Request.QueryString / request.getParameter)
    int sayfa = Math.max(1, Util.sayi(request.getParameter("sayfa"), 1));
    String sayfaBasligi = "Forum", aktif = "forum";
%><%@ include file="/inc/ust.jspf" %>

<h1>Forum</h1>
<p class="aciklama">Sınıf arkadaşlarımızla ortak mesajlaşma alanı. Mesajlar en yeniden en eskiye sıralanır.</p>

<% if (!hatalar.isEmpty()) { %>
<div class="hata"><ul><% for (String hm : hatalar) { %><li><%= Util.h(hm) %></li><% } %></ul></div>
<% } %>

<% if (girisli) { %>
<form class="kart" method="post" action="forum.jsp">
    <div class="form-tablo">
        <label for="konu">Konu</label>
        <input type="text" id="konu" name="konu" maxlength="150" required value="<%= Util.h(konu) %>">
        <label for="mesaj">Mesajınız</label>
        <textarea id="mesaj" name="mesaj" maxlength="3000" rows="4" required><%= Util.h(mesaj) %></textarea>
        <div class="tam"><input type="submit" value="Mesajı Gönder"></div>
    </div>
</form>
<% } else { %>
<div class="kart">Foruma mesaj yazmak için <a href="giris.jsp?geri=/forum.jsp">oturum açın</a> veya <a href="kayit.jsp">kayıt olun</a>.</div>
<% } %>

<%
    try (Connection c = Db.baglan()) {
        long toplam = Db.sayi(c, "SELECT COUNT(*) FROM forum_mesajlari");
        int sayfaSayisi = (int) Math.max(1, (toplam + SAYFA_BOYU - 1) / SAYFA_BOYU);
        if (sayfa > sayfaSayisi) sayfa = sayfaSayisi;
%>
<h2>Mesajlar <small class="ipucu">(toplam <%= toplam %> mesaj, sayfa <%= sayfa %> / <%= sayfaSayisi %>)</small></h2>
<div class="tablo-kutu">
<table class="liste">
    <thead>
    <tr><th>Tarih / Saat</th><th>Gönderen</th><th>Konu</th><th>Mesaj</th><% if (girisli) { %><th>İşlem</th><% } %></tr>
    </thead>
    <tbody>
    <%
        try (PreparedStatement ps = Db.hazirla(c,
                "SELECT f.*, u.ad, u.soyad FROM forum_mesajlari f JOIN uyeler u ON u.id = f.uye_id "
                        + "ORDER BY f.tarih DESC, f.id DESC LIMIT ? OFFSET ?", SAYFA_BOYU, (sayfa - 1) * SAYFA_BOYU);
             ResultSet rs = ps.executeQuery()) {
            boolean bulundu = false;
            while (rs.next()) {
                bulundu = true;
                int mid = rs.getInt("id");
                boolean yetkili = admin || (girisli && uid == rs.getInt("uye_id"));
    %>
    <tr>
        <td class="tarih"><%= Util.zaman(rs.getTimestamp("tarih"), tz) %></td>
        <td class="kisi"><a href="kisi.jsp?id=<%= rs.getInt("uye_id") %>"><%= Util.h(rs.getString("ad") + " " + rs.getString("soyad")) %></a></td>
        <td><strong><%= Util.h(rs.getString("konu")) %></strong></td>
        <td><%= Util.metin(rs.getString("mesaj")) %>
            <% if (rs.getTimestamp("duzenlenme") != null) { %><div class="duzenlendi">(düzenlendi)</div><% } %></td>
        <% if (girisli) { %>
        <td class="tarih">
            <% if (yetkili) { %>
            <a href="duzenle.jsp?tur=forum&amp;id=<%= mid %>">Düzenle</a> |
            <form class="satir-ici" method="post" action="sil.jsp" data-onay="Bu mesaj silinsin mi?">
                <input type="hidden" name="tur" value="forum"><input type="hidden" name="id" value="<%= mid %>">
                <input type="hidden" name="geri" value="/forum.jsp?sayfa=<%= sayfa %>">
                <button class="link-dugme tehlike">Sil</button>
            </form>
            <% } %>
        </td>
        <% } %>
    </tr>
    <%
            }
            if (!bulundu) {
    %><tr><td colspan="5">Henüz mesaj yazılmamış. İlk mesajı siz yazın!</td></tr><%
            }
        }
    %>
    </tbody>
</table>
</div>

<% if (sayfaSayisi > 1) { %>
<div class="sayfalama">
    <% if (sayfa > 1) { %><a href="forum.jsp?sayfa=<%= sayfa - 1 %>">&laquo; Önceki</a><% } %>
    <% for (int i = 1; i <= sayfaSayisi; i++) {
           if (i == sayfa) { %><span class="aktif"><%= i %></span><% }
           else { %><a href="forum.jsp?sayfa=<%= i %>"><%= i %></a><% }
       } %>
    <% if (sayfa < sayfaSayisi) { %><a href="forum.jsp?sayfa=<%= sayfa + 1 %>">Sonraki &raquo;</a><% } %>
</div>
<% } %>
<%
    }
%>
<%@ include file="/inc/alt.jspf" %>
