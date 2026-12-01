<%@ include file="/inc/ortak.jspf" %><%
    // Fotoğraf yükleme (multipart ayarı web.xml'de). Büyük ve küçük (thumbnail) sürüm veritabanına kaydedilir.
    if (girisGerekli(girisli, request, response)) return;
    List<String> hatalar = new ArrayList<>();
    String baslik = "", aciklama = "";

    if ("POST".equals(request.getMethod())) {
        baslik = Util.kirp(request.getParameter("baslik"));
        aciklama = Util.kirp(request.getParameter("aciklama"));
        if (Util.bos(baslik)) hatalar.add("Başlık boş olamaz.");
        Resim.Islenmis r = null;
        try {
            Part p = request.getPart("foto");
            if (p == null || p.getSize() == 0) hatalar.add("Bir fotoğraf dosyası seçiniz.");
            else {
                r = Resim.isle(p.getInputStream().readAllBytes(), 1200, 360, false);
                if (r == null) hatalar.add("Seçilen dosya bir resim değil (JPG, PNG veya GIF yükleyin).");
            }
        } catch (IllegalStateException e) {
            hatalar.add("Fotoğraf en fazla 8 MB olabilir.");
        }
        if (hatalar.isEmpty()) {
            int yeniId;
            try (Connection c = Db.baglan();
                 PreparedStatement ps = Db.hazirla(c,
                         "INSERT INTO fotograflar (uye_id, baslik, aciklama, veri, kucuk, genislik, yukseklik) VALUES (?,?,?,?,?,?,?) RETURNING id",
                         uid, baslik, Util.nullIfBos(aciklama), r.buyuk(), r.kucuk(), r.genislik(), r.yukseklik());
                 ResultSet rs = ps.executeQuery()) {
                rs.next();
                yeniId = rs.getInt(1);
            }
            bildir(session, "Fotoğraf eklendi. İsterseniz şimdi kişileri etiketleyebilirsiniz.");
            response.sendRedirect("fotograf.jsp?id=" + yeniId);
            return;
        }
    }
    String sayfaBasligi = "Fotoğraf Ekle", aktif = "fotograflar";
%><%@ include file="/inc/ust.jspf" %>

<h1>Fotoğraf Ekle</h1>
<% if (!hatalar.isEmpty()) { %>
<div class="hata"><ul><% for (String hm : hatalar) { %><li><%= Util.h(hm) %></li><% } %></ul></div>
<% } %>
<form class="kart" method="post" action="foto-ekle.jsp" enctype="multipart/form-data">
    <div class="form-tablo">
        <label for="baslik">Başlık</label>
        <input type="text" id="baslik" name="baslik" maxlength="150" required value="<%= Util.h(baslik) %>">
        <label for="aciklama">Açıklama</label>
        <textarea id="aciklama" name="aciklama" maxlength="1000" rows="3"><%= Util.h(aciklama) %></textarea>
        <label for="foto">Fotoğraf</label>
        <div>
            <input type="file" id="foto" name="foto" accept="image/jpeg,image/png,image/gif" required>
            <div class="ipucu">JPG, PNG veya GIF; en fazla 8 MB. Büyük fotoğraflar otomatik küçültülür.</div>
        </div>
        <div class="tam"><input type="submit" value="Yükle"> <a class="dugme ikincil" href="fotograflar.jsp">Vazgeç</a></div>
    </div>
</form>
<%@ include file="/inc/alt.jspf" %>
