<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Recargas</title>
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
                <span class="sit-brand-subtitle">Punto de Recarga Autorizado</span>
            </span>
        </a>
        <nav class="sit-nav">
            <a href="${pageContext.request.contextPath}/app/dashboard">Inicio</a>
            <a href="${pageContext.request.contextPath}/app/emision">Emisión</a>
            <a href="${pageContext.request.contextPath}/app/recargas" class="activo">Recargas</a>
            <a href="${pageContext.request.contextPath}/app/lector">Lector</a>
            <a href="${pageContext.request.contextPath}/app/tarjetas">Tarjetas</a>
        </nav>
    </div>
</header>

<div class="container narrow">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Recarga de Saldo</h1>
            <p class="sub">Abono inmediato a tarjetas activas del SIT.</p>
        </div>
        <a href="${pageContext.request.contextPath}/app/dashboard" class="link-volver">&larr; Volver</a>
    </div>

    <c:if test="${not empty error}"><div class="alerta error"><c:out value="${error}"/></div></c:if>
    <c:if test="${not empty exito}"><div class="alerta ok"><c:out value="${exito}"/></div></c:if>

    <form action="${pageContext.request.contextPath}/app/recargas" method="post" autocomplete="off">
        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
        <label for="numeroTarjeta">Código de tarjeta (UID)</label>
        <input id="numeroTarjeta" type="text" name="numeroTarjeta" placeholder="Ej. SIT-100001" maxlength="30" required autofocus>
        <label for="monto">Monto a recargar (S/)</label>
        <input id="monto" type="text" name="monto" placeholder="Ej. 10.00" maxlength="7" required>
        <button type="submit" style="width: 100%;">💳 Confirmar recarga</button>
    </form>
</div>
</body>
</html>
