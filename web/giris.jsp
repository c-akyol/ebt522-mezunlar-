<%@ include file="/inc/ortak.jspf" %><%
    String geri = request.getParameter("geri");
    // Yalnızca site içi göreli adreslere geri dön (açık yönlendirme olmasın)
    if (geri == null || !geri.startsWith("/") || geri.startsWith("//")) geri = "/index.jsp";
    String eposta = "", hata = null;

    if ("POST".equals(request.getMethod())) {
        eposta = Util.kirp(request.getParameter("eposta"));
        String sifre = request.getParameter("sifre");
        try (Connection c = Db.baglan();
             PreparedStatement ps = Db.hazirla(c, "SELECT id, ad, sifre_hash FROM uyeler WHERE lower(eposta) = lower(?)", eposta);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next() && Util.sifreDogrula(sifre, rs.getString("sifre_hash"))) {
                session.invalidate();                    // oturum sabitleme saldırısına karşı yeni oturum
                HttpSession yeni = request.getSession(true);
                yeni.setAttribute("uid", rs.getInt("id"));
                if (request.getParameter("hatirla") != null) yeni.setMaxInactiveInterval(7 * 24 * 3600);
                bildir(yeni, "Hoş geldin " + rs.getString("ad") + "!");
                response.sendRedirect(request.getContextPath() + geri);
                return;
            }
            hata = "E-posta adresi veya şifre hatalı.";
        }
    }
    String sayfaBasligi = "Oturum Aç", aktif = "";
%><%@ include file="/inc/ust.jspf" %>

<div style="max-width:480px; margin:0 auto">
    <h1>Oturum Aç</h1>
    <p class="aciklama">Forumda yazmak, yorum yapmak ve fotoğraf eklemek için oturum açın.</p>
    <% if (hata != null) { %><div class="hata"><%= hata %></div><% } %>
    <form class="kart" method="post" action="giris.jsp">
        <input type="hidden" name="geri" value="<%= Util.h(geri) %>">
        <p><label for="eposta"><strong>E-posta</strong></label><br>
            <input type="email" id="eposta" name="eposta" required autofocus value="<%= Util.h(eposta) %>"></p>
        <p><label for="sifre"><strong>Şifre</strong></label><br>
            <input type="password" id="sifre" name="sifre" required autocomplete="current-password"></p>
        <p><label><input type="checkbox" name="hatirla" value="1"> Beni bir hafta hatırla</label></p>
        <p><input type="submit" value="Oturum Aç"></p>
        <p class="ipucu">Hesabınız yok mu? <a href="kayit.jsp">Kayıt olun</a>.</p>
    </form>
</div>
<%@ include file="/inc/alt.jspf" %>
