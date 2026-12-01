<%@ include file="/inc/ortak.jspf" %><%
    String ara = Util.kirp(request.getParameter("ara"));
    String sayfaBasligi = "Kişiler", aktif = "kisiler";
%><%@ include file="/inc/ust.jspf" %>

<h1>Kişiler</h1>
<p class="aciklama">Sınıfımızın tüm üyeleri. Bir kişinin sayfasına gitmek için resmine tıklayın.</p>

<form method="get" action="kisiler.jsp" style="margin-bottom:16px; display:flex; gap:8px; flex-wrap:wrap">
    <input type="text" name="ara" placeholder="İsim veya şehir ara..." value="<%= Util.h(ara) %>" style="max-width:300px">
    <input type="submit" value="Ara">
    <% if (!Util.bos(ara)) { %><a class="dugme ikincil" href="kisiler.jsp">Tümünü Göster</a><% } %>
</form>

<div class="galeri kisiler">
<%
    String sql = "SELECT id, ad, soyad, sehir, is_bilgisi FROM uyeler";
    Object[] p = {};
    if (!Util.bos(ara)) {
        sql += " WHERE (ad || ' ' || soyad) ILIKE ? OR sehir ILIKE ?";
        p = new Object[]{"%" + ara + "%", "%" + ara + "%"};
    }
    sql += " ORDER BY ad, soyad";
    try (Connection c = Db.baglan(); PreparedStatement ps = Db.hazirla(c, sql, p); ResultSet rs = ps.executeQuery()) {
        int n = 0;
        while (rs.next()) {
            n++;
            int id = rs.getInt("id");
            String adSoyad = rs.getString("ad") + " " + rs.getString("soyad");
%>
    <a class="oge" href="kisi.jsp?id=<%= id %>">
        <img src="resim.jsp?tur=kisi&amp;boy=k&amp;id=<%= id %>" alt="<%= Util.h(adSoyad) %>" width="240" height="240" loading="lazy">
        <div class="ad"><%= Util.h(adSoyad) %>
            <small><%= Util.h(rs.getString("is_bilgisi") != null ? rs.getString("is_bilgisi") : rs.getString("sehir")) %></small></div>
    </a>
<%
        }
        if (n == 0) out.print("<p>Aramanıza uyan kişi bulunamadı.</p>");
    }
%>
</div>
<%@ include file="/inc/alt.jspf" %>
