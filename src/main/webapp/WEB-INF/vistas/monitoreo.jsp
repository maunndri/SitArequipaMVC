<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Estado del Servicio</title>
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
                <span class="sit-brand-subtitle">Estado Operativo del Servicio y Respaldo Automático</span>
            </span>
        </a>
        <div style="display: flex; align-items: center; gap: 12px;">
            <span class="user-pill">
                <span>👤 <c:out value="${nombreUsuario}"/></span>
                <span class="rol-tag"><c:out value="${rolUsuario}"/></span>
            </span>
            <a href="${pageContext.request.contextPath}/app/dashboard" class="link-volver">&larr; Centro de Control</a>
        </div>
    </div>
</header>

<div class="container">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Estado del Servicio SIT Arequipa</h1>
            <p class="sub">Resumen operativo de disponibilidad de los módulos de atención al pasajero y copias de seguridad.</p>
        </div>
    </div>

    <c:if test="${not empty mensajeExito}">
        <div class="alerta ok"><strong>Operación completada:</strong> <c:out value="${mensajeExito}"/></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alerta error"><c:out value="${error}"/></div>
    </c:if>

    <div class="tarifas-strip">
        <div class="tarifa-pill">
            <small>Plataforma de Emisión y Recargas</small>
            <strong style="color: var(--sit-green-dark);">En línea</strong>
        </div>
        <div class="tarifa-pill">
            <small>Validadores de Buses SIT</small>
            <strong style="color: var(--sit-green-dark);">Operativos</strong>
        </div>
        <div class="tarifa-pill">
            <small>Respaldo Automático Diario</small>
            <strong style="color: var(--sit-blue);">Activo (02:00 AM)</strong>
        </div>
    </div>

    <div style="display: flex; gap: 12px; flex-wrap: wrap; margin-top: 18px;">
        <form action="${pageContext.request.contextPath}/app/monitoreo" method="post" style="margin: 0;">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <input type="hidden" name="tarea" value="respaldo">
            <button type="submit" style="margin-top: 0;">💾 Guardar Copia de Seguridad Ahora</button>
        </form>
        <form action="${pageContext.request.contextPath}/app/monitoreo" method="post" style="margin: 0;">
            <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
            <input type="hidden" name="tarea" value="limpiar_tmp">
            <button type="submit" class="secundario" style="margin-top: 0;">🧹 Optimizar Archivos Temporales</button>
        </form>
    </div>
</div>
</body>
</html>
