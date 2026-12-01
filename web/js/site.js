/* Sitenin tüm sayfalarında çalışan küçük betikler */
(function () {
    "use strict";

    // 1) Tarih-saat düzeltme: tarayıcının saat dilimini çereze yaz, sunucu bir sonraki
    //    istekte saatleri bu dilime göre biçimlendirir.
    var tz = "Europe/Istanbul";
    try { tz = Intl.DateTimeFormat().resolvedOptions().timeZone || tz; } catch (e) {}
    var mevcut = (document.cookie.match(/(?:^|; )tz=([^;]*)/) || [])[1];
    if (decodeURIComponent(mevcut || "") !== tz) {
        document.cookie = "tz=" + encodeURIComponent(tz) + "; path=/; max-age=31536000; SameSite=Lax";
    }

    // Çerez ilk kez yazılıyorsa sayfadaki saatleri istemci tarafında da yerel saate çevir.
    function iki(n) { return (n < 10 ? "0" : "") + n; }
    var zamanlar = document.querySelectorAll("time.yerel[datetime]");
    for (var i = 0; i < zamanlar.length; i++) {
        var d = new Date(zamanlar[i].getAttribute("datetime"));
        if (!isNaN(d)) {
            zamanlar[i].textContent = iki(d.getDate()) + "." + iki(d.getMonth() + 1) + "." + d.getFullYear()
                + " " + iki(d.getHours()) + ":" + iki(d.getMinutes());
            zamanlar[i].title = "Yerel saat (" + tz + ")";
        }
    }
    var tzAd = document.getElementById("tz-ad");
    if (tzAd) tzAd.textContent = tz;

    // 2) Silme gibi geri alınamaz işlemlerden önce onay iste
    document.addEventListener("submit", function (e) {
        var mesaj = e.target.getAttribute("data-onay");
        if (mesaj && !window.confirm(mesaj)) e.preventDefault();
    });

    // 3) Textarea karakter sayacı
    var alanlar = document.querySelectorAll("textarea[maxlength]");
    for (var j = 0; j < alanlar.length; j++) {
        (function (ta) {
            var s = document.createElement("small");
            s.className = "sayac";
            ta.parentNode.insertBefore(s, ta.nextSibling);
            function guncelle() { s.textContent = ta.value.length + " / " + ta.getAttribute("maxlength"); }
            ta.addEventListener("input", guncelle);
            guncelle();
        })(alanlar[j]);
    }
})();
