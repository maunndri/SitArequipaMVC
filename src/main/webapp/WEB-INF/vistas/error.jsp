<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%-- Security Misconfiguration / fuga de información (Semana 14):
     nunca se muestran mensajes de excepción, trazas ni errores SQL al usuario final.
     El detalle técnico queda solo en el log del servidor. --%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Error</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/estilos.css">
</head>
<body>
<header class="sit-header">
    <div class="sit-header-inner">
        <a href="${pageContext.request.contextPath}/app/dashboard" class="sit-brand">
            <img src="${pageContext.request.contextPath}/img/logo-sit.png" alt="SIT Arequipa" class="logo-dashboard" height="54" width="96">
            <span class="sit-brand-divider"></span>
            <span class="sit-brand-text">
                <span class="sit-brand-title">Sistema Integrado de Transporte</span>
                <span class="sit-brand-subtitle">Centro de Control</span>
            </span>
        </a>
    </div>
</header>

<div class="container narrow">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>No se pudo completar la solicitud</h1>
        </div>
    </div>
    <c:set var="codigo" value="${requestScope['javax.servlet.error.status_code']}"/>
    <c:choose>
        <c:when test="${codigo == 403}"><p>No tiene permiso para realizar esta acción o la solicitud no es válida. Recargue la página e intente de nuevo.</p></c:when>
        <c:when test="${codigo == 404}"><p>El recurso solicitado no existe.</p></c:when>
        <c:otherwise><p>Ocurrió un problema. Por favor, vuelva a intentarlo o contacte al administrador.</p></c:otherwise>
    </c:choose>
    <c:if test="${not empty codigo}">
        <div class="alerta error" style="font-weight:700;">Código de estado HTTP: <c:out value="${codigo}"/></div>
    </c:if>
    <p style="margin-top: 20px;"><a href="${pageContext.request.contextPath}/app/dashboard" class="link-volver">&larr; Ir al inicio</a></p>
</div>
</body>
</html>
