<%@ include file="/inc/ortak.jspf" %><%
    // Üyelerin bilgileri veritabanından alınıp tablo halinde listelenir. Sütun başlığına tıklayınca sıralanır.
    Map<String, String> siralar = new LinkedHashMap<>();
    siralar.put("ad", "ad, soyad");
    siralar.put("soyad", "soyad, ad");
    siralar.put("sehir", "sehir NULLS LAST, ad");
    siralar.put("okul", "okul NULLS LAST, ad");
    siralar.put("is", "is_bilgisi NULLS LAST, ad");
    siralar.put("yil", "mezuniyet_yili NULLS LAST, ad");
    String sirala = request.getParameter("sirala");
    if (!siralar.containsKey(sirala)) sirala = "ad";
    String sayfaBasligi = "Kim, Nerede, Ne Yapıyor?", aktif = "kimnerede";
%><%@ include file="/inc/ust.jspf" %>
<%!
    static String baslik(String anahtar, String yazi, String secili) {
        return "<a href=\"kim-nerede.jsp?sirala=" + anahtar + "\">" + yazi + (anahtar.equals(secili) ? " ▲" : "") + "</a>";
    }
%>
<h1>Kim, Nerede, Ne Yapıyor?</h1>
<p class="aciklama">Sınıf arkadaşlarımızın güncel bilgileri. Bilgilerinizi <a href="kayit.jsp?duzenle=1">profil sayfanızdan</a> güncelleyebilirsiniz.</p>

<div class="tablo-kutu">
<table class="liste">
    <thead>
    <tr>
        <th><%= baslik("ad", "Ad", sirala) %></th>
        <th><%= baslik("soyad", "Soyad", sirala) %></th>
        <th><%= baslik("sehir", "Şehir", sirala) %></th>
        <th>Adres</th>
        <th>Telefon</th>
        <th><%= baslik("okul", "Şimdiki Okulu", sirala) %></th>
        <th><%= baslik("is", "İşi", sirala) %></th>
        <th><%= baslik("yil", "Mezuniyet", sirala) %></th>
        <th>E-posta</th>
        <th>Web</th>
        <th>Facebook</th>
        <th>X / Twitter</th>
    </tr>
    </thead>
    <tbody>
<%
    try (Connection c = Db.baglan();
         PreparedStatement ps = c.prepareStatement("SELECT * FROM uyeler ORDER BY " + siralar.get(sirala));
         ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
            String web = rs.getString("web"), fb = rs.getString("facebook"), tw = rs.getString("twitter");
            String twAd = tw == null ? null : tw.replaceFirst("^@", "");
%>
    <tr>
        <td><a href="kisi.jsp?id=<%= rs.getInt("id") %>"><%= Util.h(rs.getString("ad")) %></a></td>
        <td><%= Util.h(rs.getString("soyad")) %></td>
        <td><%= Util.h(rs.getString("sehir")) %></td>
        <td><%= Util.h(rs.getString("adres")) %></td>
        <td class="tarih"><%= Util.h(rs.getString("telefon")) %></td>
        <td><%= Util.h(rs.getString("okul")) %></td>
        <td><%= Util.h(rs.getString("is_bilgisi")) %></td>
        <td><%= Util.h(rs.getObject("mezuniyet_yili")) %></td>
        <td><a href="mailto:<%= Util.h(rs.getString("eposta")) %>"><%= Util.h(rs.getString("eposta")) %></a></td>
        <td><% if (web != null) { %><a href="<%= Util.h(web) %>" target="_blank" rel="noopener">Site</a><% } %></td>
        <td><% if (fb != null) { %><a href="https://www.facebook.com/<%= Util.h(java.net.URLEncoder.encode(fb, "UTF-8")) %>" target="_blank" rel="noopener"><%= Util.h(fb) %></a><% } %></td>
        <td><% if (tw != null) { %><a href="https://x.com/<%= Util.h(java.net.URLEncoder.encode(twAd, "UTF-8")) %>" target="_blank" rel="noopener">@<%= Util.h(twAd) %></a><% } %></td>
    </tr>
<%
        }
    }
%>
    </tbody>
</table>
</div>
<%@ include file="/inc/alt.jspf" %>
