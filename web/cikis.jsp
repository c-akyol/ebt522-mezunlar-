<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %><%
    session.invalidate();
    request.getSession(true).setAttribute("bildiri", "Oturumunuz kapatıldı. Görüşmek üzere!");
    response.sendRedirect("index.jsp");
%>
