<%@ include file="/inc/ortak.jspf" %><%
    /*
     * HARİTA: KGM Türkiye turistik yol haritası üzerinde JSP ile kaydırma (pan) ve yakınlaştırma (zoom).
     *
     * Haritanın durumu URL'deki parametrelerle sunucuya gönderilir:
     *   x, y : görünen alanın merkezi (orijinal 7000x3937 px resimdeki piksel koordinatı)
     *   z    : yakınlaştırma seviyesi (OLCEKLER dizisindeki sıra)
     * JSP bu değerlere göre, taşan kısmı gizlenmiş (overflow:hidden) bir pencere DIV'i içinde
     * harita DIV'inin boyutunu (width/height) ve konumunu (left/top) stil olarak hesaplar.
     * Yön ve zoom düğmeleri yeni x, y, z değerleriyle aynı sayfaya link verir.
     * JavaScript yalnızca ek kolaylık sağlar (fareyle sürükleme, tıklanan yere gitme).
     */
    final int HARITA_G = 7000, HARITA_Y = 3937;           // orijinal resim boyutu
    final double[] OLCEKLER = {0.1, 0.16, 0.25, 0.4, 0.6, 0.8, 1.0};
    final int PENCERE_G = 800, PENCERE_Y = 520;            // hesaplamalarda kullanılan pencere boyutu

    int z = Math.max(0, Math.min(OLCEKLER.length - 1, Util.sayi(request.getParameter("z"), 0)));
    double olcek = OLCEKLER[z];
    int x = Util.sayi(request.getParameter("x"), HARITA_G / 2);
    int y = Util.sayi(request.getParameter("y"), HARITA_Y / 2);

    // Merkez, pencere haritanın dışına taşmayacak şekilde sınırlandırılır
    int yarimG = (int) Math.round(PENCERE_G / 2.0 / olcek), yarimY = (int) Math.round(PENCERE_Y / 2.0 / olcek);
    x = yarimG * 2 >= HARITA_G ? HARITA_G / 2 : Math.max(yarimG, Math.min(HARITA_G - yarimG, x));
    y = yarimY * 2 >= HARITA_Y ? HARITA_Y / 2 : Math.max(yarimY, Math.min(HARITA_Y - yarimY, y));

    // Bir kaydırma adımı: pencerenin %40'ı kadar (orijinal resim pikseli cinsinden)
    int adimX = (int) Math.round(PENCERE_G * 0.4 / olcek), adimY = (int) Math.round(PENCERE_Y * 0.4 / olcek);

    // Harita DIV'inin stil değerleri
    int haritaG = (int) Math.round(HARITA_G * olcek), haritaY = (int) Math.round(HARITA_Y * olcek);
    int solKayma = (int) Math.round(x * olcek), ustKayma = (int) Math.round(y * olcek);
    String resim = olcek <= 0.16 ? "img/harita-kucuk.jpg" : "img/harita.jpg";

    String[][] sehirler = {
            {"Sakarya", "1834", "826"}, {"İstanbul", "1340", "720"}, {"Ankara", "2585", "1205"},
            {"İzmir", "655", "1825"}, {"Antalya", "1875", "2576"}, {"Adana", "3530", "2515"},
            {"Kapadokya", "3350", "1745"}, {"Trabzon", "4900", "620"}, {"Van", "6230", "1625"}};

    String sayfaBasligi = "Harita", aktif = "harita";
%><%!
    static String link(int x, int y, int z) {
        return "harita.jsp?x=" + x + "&amp;y=" + y + "&amp;z=" + z;
    }
%><%@ include file="/inc/ust.jspf" %>

<h1>Türkiye Haritası</h1>
<p class="aciklama">Karayolları Genel Müdürlüğü turistik yol haritası. Yön oklarıyla kaydırın, + / − ile yakınlaştırın.
    Haritayı fareyle sürükleyebilir, bir noktaya çift tıklayarak oraya yakınlaşabilirsiniz.</p>

<div class="harita-duzen">
    <div>
        <%-- Pencere: haritanın yalnızca bir kısmını gösterir (overflow:hidden) --%>
        <div class="harita-pencere" id="pencere" style="height:<%= PENCERE_Y %>px">
            <%-- Harita: boyutu zoom'a, konumu merkez noktaya göre JSP tarafından hesaplanır --%>
            <div id="harita" style="position:absolute; width:<%= haritaG %>px; height:<%= haritaY %>px;
                    left:calc(50% - <%= solKayma %>px); top:calc(50% - <%= ustKayma %>px);
                    background-image:url('<%= resim %>'); background-size:100% 100%; background-repeat:no-repeat;"></div>
        </div>
        <div class="harita-durum" id="durum">
            Merkez: (<%= x %>, <%= y %>) px · Yakınlaştırma: %<%= Math.round(olcek * 100) %>
            · Görünen alan: yaklaşık <%= Math.min(HARITA_G, yarimG * 2) %> × <%= Math.min(HARITA_Y, yarimY * 2) %> px
        </div>
    </div>

    <aside class="kart">
        <div class="harita-kontroller">
            <a href="<%= link(x - adimX, y - adimY, z) %>" data-dx="-1" data-dy="-1" title="Sol üst">↖</a>
            <a href="<%= link(x, y - adimY, z) %>" data-dx="0" data-dy="-1" title="Yukarı">↑</a>
            <a href="<%= link(x + adimX, y - adimY, z) %>" data-dx="1" data-dy="-1" title="Sağ üst">↗</a>
            <a href="<%= link(x - adimX, y, z) %>" data-dx="-1" data-dy="0" title="Sola">←</a>
            <a href="harita.jsp" title="Tüm harita">⌂</a>
            <a href="<%= link(x + adimX, y, z) %>" data-dx="1" data-dy="0" title="Sağa">→</a>
            <a href="<%= link(x - adimX, y + adimY, z) %>" data-dx="-1" data-dy="1" title="Sol alt">↙</a>
            <a href="<%= link(x, y + adimY, z) %>" data-dx="0" data-dy="1" title="Aşağı">↓</a>
            <a href="<%= link(x + adimX, y + adimY, z) %>" data-dx="1" data-dy="1" title="Sağ alt">↘</a>
        </div>
        <div class="zoom-dugmeleri">
            <a class="dugme" href="<%= link(x, y, Math.min(z + 1, OLCEKLER.length - 1)) %>" data-zoom="1">+ Yakınlaş</a>
            <a class="dugme ikincil" href="<%= link(x, y, Math.max(z - 1, 0)) %>" data-zoom="-1">− Uzaklaş</a>
        </div>
        <div class="zoom-seviye">
            <% for (int i = 0; i < OLCEKLER.length; i++) { %>
            <a href="<%= link(x, y, i) %>" data-z="<%= i %>" class="<%= i == z ? "aktif" : "" %>" title="%<%= Math.round(OLCEKLER[i] * 100) %>"><%= i + 1 %></a>
            <% } %>
        </div>

        <strong>Genel bakış</strong>
        <div class="mini-harita" id="mini" title="Gitmek istediğiniz yere tıklayın">
            <div class="mini-cerceve" id="miniCerceve" style="
                    left:<%= String.format(Locale.ROOT, "%.2f", 100.0 * Math.max(0, x - yarimG) / HARITA_G) %>%;
                    top:<%= String.format(Locale.ROOT, "%.2f", 100.0 * Math.max(0, y - yarimY) / HARITA_Y) %>%;
                    width:<%= String.format(Locale.ROOT, "%.2f", Math.min(100.0, 100.0 * yarimG * 2 / HARITA_G)) %>%;
                    height:<%= String.format(Locale.ROOT, "%.2f", Math.min(100.0, 100.0 * yarimY * 2 / HARITA_Y)) %>%"></div>
        </div>

        <p style="margin-bottom:6px"><strong>Hızlı git</strong></p>
        <div class="sehir-linkleri">
            <% for (String[] s : sehirler) { %>
            <a href="<%= link(Integer.parseInt(s[1]), Integer.parseInt(s[2]), Math.max(z, 4)) %>"><%= s[0] %></a>
            <% } %>
        </div>
        <p class="ipucu">Harita kaynağı: <a href="https://www.kgm.gov.tr/SiteCollectionImages/KGMimages/Haritalar/turistik.jpg" target="_blank" rel="noopener">kgm.gov.tr</a></p>
    </aside>
</div>

<script>
/* İsteğe bağlı kolaylıklar: sürükleyerek kaydırma, çift tıklayarak yakınlaşma, mini haritaya tıklama.
   Sürükleme bitince yeni merkez URL'ye yazılır ve tüm düğme linkleri yeni konuma göre güncellenir;
   böylece sonraki her tıklama yine JSP'ye doğru x, y, z değerlerini gönderir. */
(function () {
    var G = <%= HARITA_G %>, Y = <%= HARITA_Y %>, OLCEKLER = [<%= Arrays.toString(OLCEKLER).replaceAll("[\\[\\]]", "") %>];
    var PG = <%= PENCERE_G %>, PY = <%= PENCERE_Y %>;
    var durum = { x: <%= x %>, y: <%= y %>, z: <%= z %> };
    var pencere = document.getElementById("pencere"), harita = document.getElementById("harita");
    var cerceve = document.getElementById("miniCerceve");

    function olcek() { return OLCEKLER[durum.z]; }
    function sinirla() {
        var yg = pencere.clientWidth / 2 / olcek(), yy = pencere.clientHeight / 2 / olcek();
        durum.x = yg * 2 >= G ? G / 2 : Math.max(yg, Math.min(G - yg, durum.x));
        durum.y = yy * 2 >= Y ? Y / 2 : Math.max(yy, Math.min(Y - yy, durum.y));
        durum.x = Math.round(durum.x); durum.y = Math.round(durum.y);
    }
    function url(x, y, z) { return "harita.jsp?x=" + Math.round(x) + "&y=" + Math.round(y) + "&z=" + z; }

    function guncelle() {
        var o = olcek();
        harita.style.left = "calc(50% - " + Math.round(durum.x * o) + "px)";
        harita.style.top = "calc(50% - " + Math.round(durum.y * o) + "px)";
        var gw = pencere.clientWidth / o, gh = pencere.clientHeight / o;
        cerceve.style.left = Math.max(0, (durum.x - gw / 2) / G * 100) + "%";
        cerceve.style.top = Math.max(0, (durum.y - gh / 2) / Y * 100) + "%";
        cerceve.style.width = Math.min(100, gw / G * 100) + "%";
        cerceve.style.height = Math.min(100, gh / Y * 100) + "%";
        var adimX = PG * 0.4 / o, adimY = PY * 0.4 / o;
        document.querySelectorAll("[data-dx]").forEach(function (a) {
            a.href = url(durum.x + a.dataset.dx * adimX, durum.y + a.dataset.dy * adimY, durum.z);
        });
        document.querySelectorAll("[data-zoom]").forEach(function (a) {
            a.href = url(durum.x, durum.y, Math.max(0, Math.min(OLCEKLER.length - 1, durum.z + +a.dataset.zoom)));
        });
        document.querySelectorAll("[data-z]").forEach(function (a) { a.href = url(durum.x, durum.y, a.dataset.z); });
        document.getElementById("durum").textContent = "Merkez: (" + durum.x + ", " + durum.y + ") px · Yakınlaştırma: %"
            + Math.round(o * 100);
        history.replaceState(null, "", url(durum.x, durum.y, durum.z));
    }

    // Pencere sunucunun varsaydığı genişlikten farklıysa (ör. telefonda) konumu düzelt
    sinirla(); guncelle();

    // Sürükleyerek kaydırma (fare ve dokunmatik)
    var surukle = null;
    pencere.addEventListener("pointerdown", function (e) {
        surukle = { px: e.clientX, py: e.clientY, x: durum.x, y: durum.y, hareket: false };
        pencere.setPointerCapture(e.pointerId);
        pencere.classList.add("suruklen");
    });
    pencere.addEventListener("pointermove", function (e) {
        if (!surukle) return;
        var dx = e.clientX - surukle.px, dy = e.clientY - surukle.py;
        if (Math.abs(dx) + Math.abs(dy) > 3) surukle.hareket = true;
        durum.x = surukle.x - dx / olcek();
        durum.y = surukle.y - dy / olcek();
        sinirla(); guncelle();
    });
    function birak() { surukle = null; pencere.classList.remove("suruklen"); }
    pencere.addEventListener("pointerup", birak);
    pencere.addEventListener("pointercancel", birak);

    // Çift tıklanan noktaya bir seviye yakınlaş (sunucuya yeni x, y, z ile istek)
    pencere.addEventListener("dblclick", function (e) {
        var r = pencere.getBoundingClientRect(), o = olcek();
        var hx = durum.x + (e.clientX - r.left - r.width / 2) / o;
        var hy = durum.y + (e.clientY - r.top - r.height / 2) / o;
        location.href = url(hx, hy, Math.min(durum.z + 1, OLCEKLER.length - 1));
    });

    // Mini haritada tıklanan yere git
    document.getElementById("mini").addEventListener("click", function (e) {
        var r = this.getBoundingClientRect();
        location.href = url((e.clientX - r.left) / r.width * G, (e.clientY - r.top) / r.height * Y, durum.z);
    });

    window.addEventListener("resize", function () { sinirla(); guncelle(); });
})();
</script>
<%@ include file="/inc/alt.jspf" %>
