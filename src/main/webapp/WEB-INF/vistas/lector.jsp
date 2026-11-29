<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Lector simulado</title>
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
                <span class="sit-brand-subtitle">Validador Embarcado de Unidad</span>
            </span>
        </a>
        <nav class="sit-nav">
            <a href="${pageContext.request.contextPath}/app/dashboard">Inicio</a>
            <a href="${pageContext.request.contextPath}/app/emision">Emisión</a>
            <a href="${pageContext.request.contextPath}/app/recargas">Recargas</a>
            <a href="${pageContext.request.contextPath}/app/lector" class="activo">Lector</a>
            <a href="${pageContext.request.contextPath}/app/tarjetas">Tarjetas</a>
            <a href="${pageContext.request.contextPath}/app/rutas">Rutas SIT</a>
        </nav>
    </div>
</header>

<div class="container narrow">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Lector Simulado</h1>
            <p class="sub">Simulación de cobro electrónico al abordar el bus.</p>
        </div>
        <a href="${pageContext.request.contextPath}/app/dashboard" class="link-volver">&larr; Volver</a>
    </div>

    <c:if test="${not empty error}"><div class="alerta error"><c:out value="${error}"/></div></c:if>
    <c:if test="${not empty resultadoMensaje}">
        <div class="alerta ${resultadoAprobado ? 'ok' : 'error'}">
            <div style="font-size: 16px; margin-bottom: 4px;">
                <strong><c:out value="${resultadoMensaje}"/></strong>
            </div>
            <div>
                Tarifa aplicada: <strong>S/ <c:out value="${resultadoTarifa}"/></strong> &middot;
                Saldo restante: <strong>S/ <c:out value="${resultadoSaldo}"/></strong>
            </div>
        </div>
    </c:if>

    <form action="${pageContext.request.contextPath}/app/lector" method="post" autocomplete="off">
        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
        <label for="uid">UID de la tarjeta</label>
        <input id="uid" type="text" name="uid" placeholder="Ej. SIT-100001" maxlength="30" required autofocus>
        <label for="idRuta">Ruta del SIT Arequipa (WikiRoutes)</label>
        <select id="idRuta" name="idRuta" required>
            <c:choose>
                <c:when test="${not empty rutasWiki}">
                    <c:forEach var="rw" items="${rutasWiki}">
                        <option value="<c:out value='${rw.idRutaSit()}'/>">
                            <c:out value="${rw.codigo()}"/> (<c:out value="${rw.unidadNegocio()}"/>) · <c:out value="${rw.origen()}"/> → <c:out value="${rw.destino()}"/>
                        </option>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <option value="1">BT 1 (C-1) · Estación Norte Río Seco → Estación Sur Lara</option>
                </c:otherwise>
            </c:choose>
        </select>
        <label for="idLector">Identificador del lector de bus</label>
        <input id="idLector" type="text" name="idLector" value="LECTOR-001" maxlength="20" required>
        <button type="submit" class="btn-naranja" style="width: 100%;">🚌 Simular lectura en unidad</button>
    </form>
</div>
</body>
</html>
