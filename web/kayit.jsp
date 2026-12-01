<%@ include file="/inc/ortak.jspf" %><%
    /*
     * Kişi Kayıt sayfası. Aynı form, oturum açmış üyenin kendi bilgilerini
     * düzenlemesi için de kullanılır (kayit.jsp?duzenle=1).
     * Form nesneleri: text, email, password, radio, checkbox, select (combobox),
     * date, tel, url, number, textarea, file, hidden, submit, reset.
     */
    boolean duzenle = "1".equals(request.getParameter("duzenle"));
    if (duzenle && girisGerekli(girisli, request, response)) return;
    if (!duzenle && girisli) { response.sendRedirect("kayit.jsp?duzenle=1"); return; }

    String[] SEHIRLER = {"Adana","Adıyaman","Afyonkarahisar","Ağrı","Aksaray","Amasya","Ankara","Antalya","Ardahan","Artvin",
            "Aydın","Balıkesir","Bartın","Batman","Bayburt","Bilecik","Bingöl","Bitlis","Bolu","Burdur","Bursa","Çanakkale",
            "Çankırı","Çorum","Denizli","Diyarbakır","Düzce","Edirne","Elazığ","Erzincan","Erzurum","Eskişehir","Gaziantep",
            "Giresun","Gümüşhane","Hakkari","Hatay","Iğdır","Isparta","İstanbul","İzmir","Kahramanmaraş","Karabük","Karaman",
            "Kars","Kastamonu","Kayseri","Kilis","Kırıkkale","Kırklareli","Kırşehir","Kocaeli","Konya","Kütahya","Malatya",
            "Manisa","Mardin","Mersin","Muğla","Muş","Nevşehir","Niğde","Ordu","Osmaniye","Rize","Sakarya","Samsun","Şanlıurfa",
            "Siirt","Sinop","Şırnak","Sivas","Tekirdağ","Tokat","Trabzon","Tunceli","Uşak","Van","Yalova","Yozgat","Zonguldak",
            "Yurt dışı"};
    String[] HOBILER = {"Kitap", "Müzik", "Spor", "Seyahat", "Fotoğraf", "Bilgisayar", "Sinema", "Doğa yürüyüşü"};
    String[] ALANLAR = {"ad", "soyad", "eposta", "cinsiyet", "dogum_tarihi", "sehir", "adres", "telefon", "okul",
            "is_bilgisi", "mezuniyet_yili", "web", "facebook", "twitter", "hakkinda"};

    Map<String, String> v = new HashMap<>();
    Set<String> secilenHobiler = new HashSet<>();
    boolean bulten = false, fotoVar = false;
    List<String> hatalar = new ArrayList<>();

    if ("POST".equals(request.getMethod())) {
        for (String a : ALANLAR) v.put(a, Util.kirp(request.getParameter(a)));
        if (request.getParameterValues("hobiler") != null) secilenHobiler.addAll(Arrays.asList(request.getParameterValues("hobiler")));
        bulten = request.getParameter("bulten") != null;
        String sifre = request.getParameter("sifre"), sifre2 = request.getParameter("sifre2");

        if (Util.bos(v.get("ad"))) hatalar.add("Ad boş bırakılamaz.");
        if (Util.bos(v.get("soyad"))) hatalar.add("Soyad boş bırakılamaz.");
        if (!Util.epostaGecerli(v.get("eposta"))) hatalar.add("Geçerli bir e-posta adresi giriniz.");
        if (!duzenle || !Util.bos(sifre)) {
            if (sifre == null || sifre.length() < 6) hatalar.add("Şifre en az 6 karakter olmalıdır.");
            else if (!sifre.equals(sifre2)) hatalar.add("Şifreler birbiriyle uyuşmuyor.");
        }
        if (Util.bos(v.get("cinsiyet"))) hatalar.add("Cinsiyet seçiniz.");
        if (Util.bos(v.get("sehir"))) hatalar.add("Oturduğunuz şehri seçiniz.");
        if (!duzenle && request.getParameter("kosullar") == null) hatalar.add("Kullanım koşullarını kabul etmelisiniz.");

        java.sql.Date dogum = null;
        if (!Util.bos(v.get("dogum_tarihi"))) {
            try { dogum = java.sql.Date.valueOf(v.get("dogum_tarihi")); }
            catch (IllegalArgumentException e) { hatalar.add("Doğum tarihi geçersiz."); }
        }
        Integer yil = null;
        if (!Util.bos(v.get("mezuniyet_yili"))) {
            int y = Util.sayi(v.get("mezuniyet_yili"), -1);
            if (y < 1950 || y > 2100) hatalar.add("Mezuniyet yılı geçersiz.");
            else yil = y;
        }

        Resim.Islenmis foto = null;
        try {
            Part p = request.getPart("foto");
            if (p != null && p.getSize() > 0) {
                foto = Resim.isle(p.getInputStream().readAllBytes(), 800, 240, true);
                if (foto == null) hatalar.add("Yüklenen dosya bir resim değil (JPG, PNG veya GIF yükleyin).");
            }
        } catch (IllegalStateException e) {
            hatalar.add("Fotoğraf en fazla 8 MB olabilir.");
        }

        if (hatalar.isEmpty()) {
            try (Connection c = Db.baglan()) {
                long ayni = Db.sayi(c, "SELECT COUNT(*) FROM uyeler WHERE lower(eposta) = lower(?) AND id <> ?",
                        v.get("eposta"), duzenle ? uid : -1);
                if (ayni > 0) {
                    hatalar.add("Bu e-posta adresiyle kayıtlı bir üye zaten var.");
                } else {
                    String hobiler = String.join(",", secilenHobiler);
                    String sql = duzenle
                            ? "UPDATE uyeler SET ad=?, soyad=?, eposta=?, cinsiyet=?, dogum_tarihi=?, sehir=?, hobiler=?, adres=?, telefon=?,"
                              + " okul=?, is_bilgisi=?, mezuniyet_yili=?, web=?, facebook=?, twitter=?, hakkinda=?, bulten=? WHERE id=?"
                            : "INSERT INTO uyeler (ad, soyad, eposta, cinsiyet, dogum_tarihi, sehir, hobiler, adres, telefon, okul,"
                              + " is_bilgisi, mezuniyet_yili, web, facebook, twitter, hakkinda, bulten, sifre_hash)"
                              + " VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?) RETURNING id";
                    int id;
                    try (PreparedStatement ps = c.prepareStatement(sql)) {
                        ps.setString(1, v.get("ad"));
                        ps.setString(2, v.get("soyad"));
                        ps.setString(3, v.get("eposta").toLowerCase(Locale.ROOT));
                        ps.setString(4, v.get("cinsiyet"));
                        ps.setDate(5, dogum);
                        ps.setString(6, v.get("sehir"));
                        ps.setString(7, Util.nullIfBos(hobiler));
                        ps.setString(8, Util.nullIfBos(v.get("adres")));
                        ps.setString(9, Util.nullIfBos(v.get("telefon")));
                        ps.setString(10, Util.nullIfBos(v.get("okul")));
                        ps.setString(11, Util.nullIfBos(v.get("is_bilgisi")));
                        ps.setObject(12, yil, Types.INTEGER);
                        ps.setString(13, Util.webAdresi(v.get("web")));
                        ps.setString(14, Util.nullIfBos(v.get("facebook")));
                        ps.setString(15, Util.nullIfBos(v.get("twitter")));
                        ps.setString(16, Util.nullIfBos(v.get("hakkinda")));
                        ps.setBoolean(17, bulten);
                        if (duzenle) {
                            ps.setInt(18, uid);
                            ps.executeUpdate();
                            id = uid;
                        } else {
                            ps.setString(18, Util.sifreOzeti(sifre));
                            try (ResultSet rs = ps.executeQuery()) { rs.next(); id = rs.getInt(1); }
                        }
                    }
                    if (duzenle && !Util.bos(sifre)) {
                        Db.calistir(c, "UPDATE uyeler SET sifre_hash=? WHERE id=?", Util.sifreOzeti(sifre), id);
                    }
                    if (foto != null) {
                        Db.calistir(c, "UPDATE uyeler SET foto=?, foto_kucuk=? WHERE id=?", foto.buyuk(), foto.kucuk(), id);
                    } else if (duzenle && request.getParameter("fotoSil") != null) {
                        Db.calistir(c, "UPDATE uyeler SET foto=NULL, foto_kucuk=NULL WHERE id=?", id);
                    }
                    if (!duzenle) {
                        session.setAttribute("uid", id);
                        bildir(session, "Kaydınız tamamlandı, hoş geldiniz " + v.get("ad") + "!");
                    } else {
                        bildir(session, "Bilgileriniz güncellendi.");
                    }
                    response.sendRedirect("kisi.jsp?id=" + id);
                    return;
                }
            }
        }
    } else if (duzenle) {
        try (Connection c = Db.baglan();
             PreparedStatement ps = Db.hazirla(c, "SELECT *, foto IS NOT NULL AS foto_var FROM uyeler WHERE id=?", uid);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                for (String a : ALANLAR) v.put(a, rs.getString(a));
                if (rs.getString("hobiler") != null) secilenHobiler.addAll(Arrays.asList(rs.getString("hobiler").split(",")));
                bulten = rs.getBoolean("bulten");
                fotoVar = rs.getBoolean("foto_var");
            }
        }
    }

    String sayfaBasligi = duzenle ? "Profilimi Düzenle" : "Kişi Kayıt", aktif = "";
%><%@ include file="/inc/ust.jspf" %>

<h1><%= sayfaBasligi %></h1>
<p class="aciklama"><%= duzenle ? "Bilgilerinizi güncelleyebilirsiniz. Şifrenizi değiştirmek istemiyorsanız şifre alanlarını boş bırakın."
        : "Sınıfımızın platformuna katılmak için formu doldurun. * ile işaretli alanlar zorunludur." %></p>

<% if (!hatalar.isEmpty()) { %>
<div class="hata"><ul><% for (String hm : hatalar) { %><li><%= Util.h(hm) %></li><% } %></ul></div>
<% } %>

<form class="kart" method="post" action="kayit.jsp" enctype="multipart/form-data">
    <% if (duzenle) { %><input type="hidden" name="duzenle" value="1"><% } %>
    <div class="form-tablo">
        <h2 class="tam" style="margin-top:0">Hesap Bilgileri</h2>

        <label for="ad">Ad *</label>
        <input type="text" id="ad" name="ad" maxlength="50" required value="<%= Util.h(v.get("ad")) %>">

        <label for="soyad">Soyad *</label>
        <input type="text" id="soyad" name="soyad" maxlength="50" required value="<%= Util.h(v.get("soyad")) %>">

        <label for="eposta">E-posta *</label>
        <input type="email" id="eposta" name="eposta" maxlength="120" required value="<%= Util.h(v.get("eposta")) %>">

        <label for="sifre">Şifre <%= duzenle ? "" : "*" %></label>
        <div>
            <input type="password" id="sifre" name="sifre" minlength="6" autocomplete="new-password" <%= duzenle ? "" : "required" %>>
            <div class="ipucu">En az 6 karakter.</div>
        </div>

        <label for="sifre2">Şifre (tekrar) <%= duzenle ? "" : "*" %></label>
        <input type="password" id="sifre2" name="sifre2" minlength="6" autocomplete="new-password" <%= duzenle ? "" : "required" %>>

        <h2 class="tam">Kişisel Bilgiler</h2>

        <label>Cinsiyet *</label>
        <div class="secenekler">
            <% for (String cs : new String[]{"Kadın", "Erkek", "Belirtmek istemiyorum"}) { %>
            <label><input type="radio" name="cinsiyet" value="<%= cs %>" <%= cs.equals(v.get("cinsiyet")) ? "checked" : "" %> required> <%= cs %></label>
            <% } %>
        </div>

        <label for="dogum_tarihi">Doğum Tarihi</label>
        <input type="date" id="dogum_tarihi" name="dogum_tarihi" value="<%= Util.h(v.get("dogum_tarihi")) %>">

        <label for="sehir">Oturduğu Şehir *</label>
        <select id="sehir" name="sehir" required>
            <option value="">-- Şehir seçiniz --</option>
            <% for (String s : SEHIRLER) { %>
            <option<%= s.equals(v.get("sehir")) ? " selected" : "" %>><%= s %></option>
            <% } %>
        </select>

        <label>Hobiler</label>
        <div class="secenekler">
            <% for (String hb : HOBILER) { %>
            <label><input type="checkbox" name="hobiler" value="<%= hb %>" <%= secilenHobiler.contains(hb) ? "checked" : "" %>> <%= hb %></label>
            <% } %>
        </div>

        <label for="foto">Profil Fotoğrafı</label>
        <div>
            <input type="file" id="foto" name="foto" accept="image/jpeg,image/png,image/gif">
            <div class="ipucu">JPG, PNG veya GIF; en fazla 8 MB. Yüklemezseniz baş harflerinizden bir resim oluşturulur.</div>
            <% if (fotoVar) { %><label class="ipucu"><input type="checkbox" name="fotoSil" value="1"> Mevcut fotoğrafımı kaldır</label><% } %>
        </div>

        <h2 class="tam">İletişim ve Kariyer</h2>

        <label for="adres">Adres</label>
        <input type="text" id="adres" name="adres" maxlength="300" value="<%= Util.h(v.get("adres")) %>">

        <label for="telefon">Telefon</label>
        <input type="tel" id="telefon" name="telefon" maxlength="30" placeholder="05xx xxx xx xx" value="<%= Util.h(v.get("telefon")) %>">

        <label for="mezuniyet_yili">Mezuniyet Yılı</label>
        <input type="number" id="mezuniyet_yili" name="mezuniyet_yili" min="1950" max="2100" value="<%= Util.h(v.get("mezuniyet_yili")) %>">

        <label for="okul">Şimdiki Okulu</label>
        <input type="text" id="okul" name="okul" maxlength="150" placeholder="Ör. Sakarya Üniversitesi (Yüksek Lisans)" value="<%= Util.h(v.get("okul")) %>">

        <label for="is_bilgisi">İşi</label>
        <input type="text" id="is_bilgisi" name="is_bilgisi" maxlength="150" placeholder="Ör. Bilişim Teknolojileri Öğretmeni" value="<%= Util.h(v.get("is_bilgisi")) %>">

        <label for="web">Web Adresi</label>
        <input type="url" id="web" name="web" maxlength="200" placeholder="https://" value="<%= Util.h(v.get("web")) %>">

        <label for="facebook">Facebook Kullanıcı Adı</label>
        <input type="text" id="facebook" name="facebook" maxlength="100" value="<%= Util.h(v.get("facebook")) %>">

        <label for="twitter">X / Twitter</label>
        <input type="text" id="twitter" name="twitter" maxlength="100" placeholder="@kullaniciadi" value="<%= Util.h(v.get("twitter")) %>">

        <label for="hakkinda">Hakkımda</label>
        <textarea id="hakkinda" name="hakkinda" maxlength="1000" rows="4"><%= Util.h(v.get("hakkinda")) %></textarea>

        <div class="tam secenekler">
            <label><input type="checkbox" name="bulten" value="1" <%= bulten ? "checked" : "" %>> Buluşma duyurularından haberdar olmak istiyorum</label>
            <% if (!duzenle) { %>
            <br><label><input type="checkbox" name="kosullar" value="1" required> Bilgilerimin sınıf arkadaşlarımla paylaşılmasını kabul ediyorum *</label>
            <% } %>
        </div>

        <div class="tam">
            <input type="submit" value="<%= duzenle ? "Kaydet" : "Kayıt Ol" %>">
            <input type="reset" value="Formu Temizle" class="dugme ikincil">
        </div>
    </div>
</form>
<%@ include file="/inc/alt.jspf" %>
