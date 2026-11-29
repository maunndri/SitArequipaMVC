<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Centro de control</title>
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
                <span class="sit-brand-subtitle">Municipalidad Provincial de Arequipa</span>
            </span>
        </a>
        <div style="display: flex; align-items: center; gap: 12px; flex-wrap: wrap;">
            <span class="user-pill">
                <span>👤 <c:out value="${nombreUsuario}"/></span>
                <span class="rol-tag"><c:out value="${rolUsuario}"/></span>
            </span>
            <form action="${pageContext.request.contextPath}/logout" method="post" style="margin: 0;">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <button type="submit" class="secundario" style="margin-top: 0; padding: 7px 14px; font-size: 13px;">Cerrar sesión</button>
            </form>
        </div>
    </div>
</header>

<div class="container">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Centro de Control SIT</h1>
            <p class="sub">Seleccione un módulo operativo de emisión, recarga, validación o liquidación.</p>
        </div>
    </div>

    <div class="tarifas-strip">
        <div class="tarifa-pill">
            <small>Tarifa General</small>
            <strong>S/ 1.30</strong>
        </div>
        <div class="tarifa-pill">
            <small>Tarifa Universitaria</small>
            <strong style="color: var(--sit-orange-dark);">S/ 0.70</strong>
        </div>
        <div class="tarifa-pill">
            <small>Tarifa Escolar</small>
            <strong style="color: var(--sit-green-dark);">S/ 0.50</strong>
        </div>
    </div>

    <c:if test="${rolUsuario ne 'PERSONAL_CONTROL'}">
        <ul class="menu">
            <li>
                <a href="${pageContext.request.contextPath}/app/emision">
                    <span class="menu-card-icon">🪪</span>
                    <span class="menu-card-title">Venta y emisión de tarjeta</span>
                    <span class="menu-card-desc">Registro de pasajeros titulares, asignación de perfil y carga inicial.</span>
                </a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/app/recargas">
                    <span class="menu-card-icon">💳</span>
                    <span class="menu-card-title">Recargas de saldo</span>
                    <span class="menu-card-desc">Abono inmediato en puntos de venta autorizados con comprobante.</span>
                </a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/app/lector">
                    <span class="menu-card-icon">🚌</span>
                    <span class="menu-card-title">Lector simulado de bus</span>
                    <span class="menu-card-desc">Validación de acceso en unidades troncales y descuento de tarifa.</span>
                </a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/app/tarjetas">
                    <span class="menu-card-icon">📋</span>
                    <span class="menu-card-title">Ver tarjetas activas</span>
                    <span class="menu-card-desc">Padrón de tarjetas emitidas, saldos vigentes y búsqueda rápida.</span>
                </a>
            </li>
            <li>
                <a href="${pageContext.request.contextPath}/app/reporte">
                    <span class="menu-card-icon">📊</span>
                    <span class="menu-card-title">Descargar Liquidación (Excel)</span>
                    <span class="menu-card-desc">Exportación contable de operaciones en formato Apache POI SXSSF.</span>
                </a>
            </li>
            <c:if test="${rolUsuario eq 'ADMINISTRADOR' or rolUsuario eq 'PERSONAL_CONTROL'}">
                <li>
                    <a href="${pageContext.request.contextPath}/app/monitoreo">
                        <span class="menu-card-icon">🛠️</span>
                        <span class="menu-card-title">Monitoreo y Mantenimiento</span>
                        <span class="menu-card-desc">Salud JVM/SO, bitácora MDC (logs/auditoria.log), Cron Jobs y backups SHA-256.</span>
                    </a>
                </li>
            </c:if>
        </ul>
    </c:if>
</div>
</body>
</html>
