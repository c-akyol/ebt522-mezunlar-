<%@ include file="/inc/ortak.jspf" %><%
    int fotoId = Util.sayi(request.getParameter("id"), -1);
    String baslik, aciklama, ekleyen;
    int genislik, yukseklik;
    Integer sahipId;
    Timestamp tarih;

    try (Connection c = Db.baglan()) {
        try (PreparedStatement ps = Db.hazirla(c,
                "SELECT f.baslik, f.aciklama, f.genislik, f.yukseklik, f.uye_id, f.tarih, u.ad || ' ' || u.soyad AS ekleyen "
                        + "FROM fotograflar f LEFT JOIN uyeler u ON u.id = f.uye_id WHERE f.id = ?", fotoId);
             ResultSet rs = ps.executeQuery()) {
            if (!rs.next()) { response.sendError(404); return; }
            baslik = rs.getString("baslik");
            aciklama = rs.getString("aciklama");
            genislik = rs.getInt("genislik");
            yukseklik = rs.getInt("yukseklik");
            sahipId = (Integer) rs.getObject("uye_id");
            tarih = rs.getTimestamp("tarih");
            ekleyen = rs.getString("ekleyen");
        }
        boolean yetkili = admin || (girisli && sahipId != null && sahipId.intValue() == uid);

        // Etiket ekleme / silme ve fotoğraf silme işlemleri
        if ("POST".equals(request.getMethod())) {
            if (girisGerekli(girisli, request, response)) return;
            String islem = request.getParameter("islem");
            if ("etiketEkle".equals(islem)) {
                double x = Util.ondalik(request.getParameter("x"), -1), y = Util.ondalik(request.getParameter("y"), -1);
                double g = Util.ondalik(request.getParameter("gen"), 0), h = Util.ondalik(request.getParameter("yuk"), 0);
                int kisi = Util.sayi(request.getParameter("kisi"), -1);
                if (x < 0 || y < 0 || g < 0.01 || h < 0.01 || x + g > 1.001 || y + h > 1.001) {
                    bildir(session, "Etiketlemek için önce fotoğraf üzerinde fareyle bir alan seçin.");
                } else if (Db.sayi(c, "SELECT COUNT(*) FROM uyeler WHERE id=?", kisi) == 0) {
                    bildir(session, "Etiketlenecek kişiyi seçin.");
                } else {
                    Db.calistir(c, "INSERT INTO foto_etiketleri (foto_id, kisi_id, x, y, gen, yuk) VALUES (?,?,?,?,?,?)",
                            fotoId, kisi, (float) x, (float) y, (float) g, (float) h);
                    bildir(session, "Etiket eklendi.");
                }
            } else if ("etiketSil".equals(islem) && yetkili) {
                Db.calistir(c, "DELETE FROM foto_etiketleri WHERE id=? AND foto_id=?", Util.sayi(request.getParameter("etiket"), -1), fotoId);
                bildir(session, "Etiket kaldırıldı.");
            } else if ("fotoSil".equals(islem) && yetkili) {
                Db.calistir(c, "DELETE FROM yorumlar WHERE hedef_tur='foto' AND hedef_id=?", fotoId);
                Db.calistir(c, "DELETE FROM fotograflar WHERE id=?", fotoId);
                bildir(session, "Fotoğraf silindi.");
                response.sendRedirect("fotograflar.jsp");
                return;
            }
            response.sendRedirect("fotograf.jsp?id=" + fotoId);
            return;
        }
    }
    String sayfaBasligi = baslik, aktif = "fotograflar";
%><%@ include file="/inc/ust.jspf" %>

<p><a href="fotograflar.jsp">&laquo; Tüm fotoğraflar</a></p>
<h1><%= Util.h(baslik) %></h1>
<p class="aciklama">Ekleyen: <%= ekleyen != null ? "<a href=\"kisi.jsp?id=" + sahipId + "\">" + Util.h(ekleyen) + "</a>" : "silinmiş üye" %>
    · <%= Util.zaman(tarih, tz) %></p>

<%
    // Etiketler: hem görüntü haritası (map/area) hem de üzerine gelince görünen kutular için
    List<Object[]> etiketler = new ArrayList<>();
    List<Object[]> kisiListesi = new ArrayList<>();
    try (Connection c = Db.baglan()) {
        try (PreparedStatement ps = Db.hazirla(c,
                "SELECT e.id, e.kisi_id, e.x, e.y, e.gen, e.yuk, u.ad || ' ' || u.soyad AS ad FROM foto_etiketleri e "
                        + "JOIN uyeler u ON u.id = e.kisi_id WHERE e.foto_id = ? ORDER BY e.x", fotoId);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) etiketler.add(new Object[]{rs.getInt(1), rs.getInt(2), rs.getFloat(3), rs.getFloat(4), rs.getFloat(5), rs.getFloat(6), rs.getString(7)});
        }
        if (girisli) {
            try (PreparedStatement ps = c.prepareStatement("SELECT id, ad || ' ' || soyad FROM uyeler ORDER BY ad, soyad");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) kisiListesi.add(new Object[]{rs.getInt(1), rs.getString(2)});
            }
        }
    }
%>

<div class="foto-alan" id="fotoAlan">
    <img id="buyukFoto" src="resim.jsp?tur=foto&amp;boy=b&amp;id=<%= fotoId %>" alt="<%= Util.h(baslik) %>"
         width="<%= genislik %>" height="<%= yukseklik %>" usemap="#etiketHaritasi">
    <% for (Object[] e : etiketler) { %>
    <div class="etiket-kutu" data-etiket="<%= e[0] %>" style="<%= String.format(Locale.ROOT, "left:%.2f%%; top:%.2f%%; width:%.2f%%; height:%.2f%%",
            (float) e[2] * 100, (float) e[3] * 100, (float) e[4] * 100, (float) e[5] * 100) %>"><span><%= Util.h(e[6]) %></span></div>
    <% } %>
</div>

<%-- Bölgesel linkler: her etiket için shape="rect" ve coords (piksel) ile kişi sayfasına link --%>
<map name="etiketHaritasi" id="etiketHaritasi">
    <% for (Object[] e : etiketler) {
        int x1 = Math.round((float) e[2] * genislik), y1 = Math.round((float) e[3] * yukseklik);
        int x2 = Math.round(((float) e[2] + (float) e[4]) * genislik), y2 = Math.round(((float) e[3] + (float) e[5]) * yukseklik); %>
    <area shape="rect" coords="<%= x1 %>,<%= y1 %>,<%= x2 %>,<%= y2 %>" href="kisi.jsp?id=<%= e[1] %>"
          alt="<%= Util.h(e[6]) %>" title="<%= Util.h(e[6]) %>" data-etiket="<%= e[0] %>" data-coords="<%= x1 %>,<%= y1 %>,<%= x2 %>,<%= y2 %>">
    <% } %>
</map>

<% if (aciklama != null) { %><p><%= Util.metin(aciklama) %></p><% } %>

<div class="kart">
    <strong>Fotoğraftakiler:</strong>
    <span class="etiket-liste">
    <% if (etiketler.isEmpty()) { %>Henüz kimse etiketlenmemiş.<% } %>
    <% for (Object[] e : etiketler) { %>
        <a href="kisi.jsp?id=<%= e[1] %>" data-etiket="<%= e[0] %>"><%= Util.h(e[6]) %></a><%
        if (admin || (girisli && sahipId != null && sahipId.intValue() == uid)) { %><form class="satir-ici" method="post" action="fotograf.jsp" data-onay="Etiket kaldırılsın mı?">
            <input type="hidden" name="id" value="<%= fotoId %>"><input type="hidden" name="islem" value="etiketSil"><input type="hidden" name="etiket" value="<%= e[0] %>">
            <button class="link-dugme tehlike" title="Etiketi kaldır">✕</button></form>&nbsp;&nbsp;<% } %>
    <% } %>
    </span>

    <% if (girisli) { %>
    <form method="post" action="fotograf.jsp" id="etiketForm" style="margin-top:12px">
        <input type="hidden" name="id" value="<%= fotoId %>">
        <input type="hidden" name="islem" value="etiketEkle">
        <input type="hidden" name="x" id="ex"><input type="hidden" name="y" id="ey">
        <input type="hidden" name="gen" id="eg"><input type="hidden" name="yuk" id="eh">
        <button type="button" class="ikincil" id="etiketModu">Kişi Etiketle</button>
        <span id="etiketAdim" hidden>
            Fotoğraf üzerinde kişinin yüzünü fareyle seçin, sonra kişiyi seçip kaydedin:
            <select name="kisi" required style="width:auto">
                <option value="">-- Kişi --</option>
                <% for (Object[] kp : kisiListesi) { %><option value="<%= kp[0] %>"><%= Util.h(kp[1]) %></option><% } %>
            </select>
            <input type="submit" value="Etiketi Kaydet">
        </span>
    </form>
    <% } %>

    <% if (admin || (girisli && sahipId != null && sahipId.intValue() == uid)) { %>
    <form method="post" action="fotograf.jsp" style="margin-top:12px" data-onay="Fotoğraf ve tüm yorumları silinsin mi?">
        <input type="hidden" name="id" value="<%= fotoId %>"><input type="hidden" name="islem" value="fotoSil">
        <button class="tehlike">Fotoğrafı Sil</button>
    </form>
    <% } %>
</div>

<script>
(function () {
    var img = document.getElementById("buyukFoto"), alan = document.getElementById("fotoAlan");
    var DOGAL_G = <%= genislik %>;

    // Fotoğraf ekrana küçültülerek sığdırıldığında area koordinatlarını da aynı oranda ölçekle
    function alanlariOlcekle() {
        var oran = img.clientWidth / DOGAL_G;
        var alanlar = document.querySelectorAll("#etiketHaritasi area");
        for (var i = 0; i < alanlar.length; i++) {
            alanlar[i].coords = alanlar[i].getAttribute("data-coords").split(",")
                .map(function (n) { return Math.round(n * oran); }).join(",");
        }
    }
    window.addEventListener("resize", alanlariOlcekle);
    if (img.complete) alanlariOlcekle(); else img.addEventListener("load", alanlariOlcekle);

    // Etiket adının üzerine gelince ilgili kutuyu göster
    var linkler = document.querySelectorAll("[data-etiket]");
    for (var i = 0; i < linkler.length; i++) {
        (function (el) {
            if (el.classList.contains("etiket-kutu")) return;
            var kutu = alan.querySelector('.etiket-kutu[data-etiket="' + el.getAttribute("data-etiket") + '"]');
            el.addEventListener("mouseenter", function () { kutu.classList.add("goster"); });
            el.addEventListener("mouseleave", function () { kutu.classList.remove("goster"); });
        })(linkler[i]);
    }

    // Etiketleme: fare ile dikdörtgen seçimi (koordinatlar 0..1 oranı olarak gönderilir)
    var mod = document.getElementById("etiketModu");
    if (!mod) return;
    var secim = null, bas = null, aktifMod = false;
    mod.addEventListener("click", function () {
        aktifMod = !aktifMod;
        alan.classList.toggle("etiketleme", aktifMod);
        img.useMap = aktifMod ? "" : "#etiketHaritasi";
        document.getElementById("etiketAdim").hidden = !aktifMod;
        mod.textContent = aktifMod ? "Etiketlemeyi İptal Et" : "Kişi Etiketle";
        if (!aktifMod && secim) { secim.remove(); secim = null; }
    });
    function konum(e) {
        var r = img.getBoundingClientRect();
        var p = e.touches ? e.touches[0] : e;
        return { x: Math.min(Math.max(p.clientX - r.left, 0), r.width), y: Math.min(Math.max(p.clientY - r.top, 0), r.height), w: r.width, h: r.height };
    }
    function basla(e) {
        if (!aktifMod) return;
        e.preventDefault();
        bas = konum(e);
        if (!secim) { secim = document.createElement("div"); secim.className = "secim-kutu"; alan.appendChild(secim); }
        ciz(bas);
    }
    function ciz(k) {
        var x = Math.min(bas.x, k.x), y = Math.min(bas.y, k.y), g = Math.abs(k.x - bas.x), h = Math.abs(k.y - bas.y);
        secim.style.left = x + "px"; secim.style.top = y + "px"; secim.style.width = g + "px"; secim.style.height = h + "px";
        document.getElementById("ex").value = (x / k.w).toFixed(4);
        document.getElementById("ey").value = (y / k.h).toFixed(4);
        document.getElementById("eg").value = (g / k.w).toFixed(4);
        document.getElementById("eh").value = (h / k.h).toFixed(4);
    }
    function hareket(e) { if (bas) { e.preventDefault(); ciz(konum(e)); } }
    function bitir() { bas = null; }
    img.addEventListener("mousedown", basla);
    img.addEventListener("touchstart", basla, { passive: false });
    window.addEventListener("mousemove", hareket);
    window.addEventListener("touchmove", hareket, { passive: false });
    window.addEventListener("mouseup", bitir);
    window.addEventListener("touchend", bitir);
    img.addEventListener("dragstart", function (e) { e.preventDefault(); });
})();
</script>

<%
    String yorumTur = "foto";
    int yorumHedef = fotoId;
    String yorumGeri = "/fotograf.jsp?id=" + fotoId;
%><%@ include file="/inc/yorumlar.jspf" %>
<%@ include file="/inc/alt.jspf" %>
