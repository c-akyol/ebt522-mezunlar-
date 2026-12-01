<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %><%
    Integer kod = (Integer) request.getAttribute("jakarta.servlet.error.status_code");
    boolean bulunamadi = kod != null && kod == 404;
    if (exception != null) application.log("Sayfa hatası", exception);
%><!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><%= bulunamadi ? "Sayfa bulunamadı" : "Bir hata oluştu" %></title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/stil.css">
</head>
<body>
<main class="kapsayici" style="text-align:center; padding-top:60px">
    <img src="<%= request.getContextPath() %>/img/kep.svg" alt="" width="80" height="80">
    <h1><%= bulunamadi ? "Aradığınız sayfa bulunamadı" : "Bir hata oluştu" %></h1>
    <p class="aciklama"><%= bulunamadi ? "Bağlantı hatalı olabilir veya içerik silinmiş olabilir."
            : "İşleminiz sırasında beklenmeyen bir sorun oluştu. Lütfen daha sonra tekrar deneyin." %></p>
    <p><a class="dugme" href="<%= request.getContextPath() %>/index.jsp">Anasayfaya dön</a></p>
</main>
</body>
</html>
