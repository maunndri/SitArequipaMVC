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

<div class="container wide">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Centro de Control SIT Arequipa</h1>
            <p class="sub">Gestión integrada de emisión de tarjetas, recargas, validación en buses, rutas WikiRoutes y liquidaciones.</p>
        </div>
        <span class="badge general" style="background: var(--sit-green-light); color: var(--sit-green-dark); padding: 6px 12px; font-size: 12.5px;">
            ● Servicio Operativo · Respaldo automático activo
        </span>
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
        <div class="tarifa-pill">
            <small>Red Oficial WikiRoutes SIT</small>
            <strong style="color: var(--sit-blue);">11 Cuencas · 79 Rutas</strong>
        </div>
    </div>

    <ul class="menu">
        <c:if test="${rolUsuario ne 'PERSONAL_CONTROL'}">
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
                    <span class="menu-card-desc">Validación de acceso en unidades del SIT y descuento de tarifa.</span>
                </a>
            </li>
        </c:if>
        <li>
            <a href="${pageContext.request.contextPath}/app/tarjetas">
                <span class="menu-card-icon">📋</span>
                <span class="menu-card-title">Ver tarjetas activas</span>
                <span class="menu-card-desc">Padrón de tarjetas emitidas, saldos vigentes y búsqueda rápida.</span>
            </a>
        </li>
        <li>
            <a href="${pageContext.request.contextPath}/app/rutas">
                <span class="menu-card-icon">🗺️</span>
                <span class="menu-card-title">Rutas y Paraderos SIT (WikiRoutes)</span>
                <span class="menu-card-desc">Mapa interactivo de rutas troncales, estructurantes y alimentadoras de Arequipa.</span>
            </a>
        </li>
        <li>
            <a href="${pageContext.request.contextPath}/app/reporte">
                <span class="menu-card-icon">📊</span>
                <span class="menu-card-title">Descargar Liquidación (Excel)</span>
                <span class="menu-card-desc">Exportación contable de operaciones en formato Apache POI SXSSF.</span>
            </a>
        </li>
    </ul>

    <!-- PANEL INTERACTIVO DE RUTAS Y PARADEROS EXTRAÍDO DE WIKIROUTES EN EL CENTRO DE CONTROL -->
    <div style="margin-top: 28px; background: #0f172a; border-radius: 16px; padding: 22px; color: #f8fafc; border: 1px solid #1e293b;">
        <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 14px;">
            <div>
                <h2 style="margin: 0; font-size: 18px; color: #ffffff;">
                    🗺️ Mapa de Rutas y Paraderos del SIT Arequipa (WikiRoutes)
                </h2>
                <p style="margin: 4px 0 0 0; font-size: 13px; color: #94a3b8;">
                    Vista rápida de la Ruta Troncal <c:out value="${rutaDestacada.codigo()}"/> (<c:out value="${rutaDestacada.origen()}"/> &leftrightarrow; <c:out value="${rutaDestacada.destino()}"/> · <c:out value="${rutaDestacada.distanciaKm()}"/> km). Haga clic en cualquier paradero para ver sus coordenadas.
                </p>
            </div>
            <div style="display: flex; gap: 8px; align-items: center; flex-wrap: wrap;">
                <select id="selectorRutaDashboard"
                        data-base-url="${pageContext.request.contextPath}/app/rutas"
                        style="margin: 0; padding: 7px 12px; border-radius: 8px; background: #1e293b; color: #f8fafc; border: 1px solid #334155; font-size: 13px;">
                    <c:forEach var="rw" items="${rutasWiki}">
                        <option value="<c:out value='${rw.idRutaSit()}'/>">
                            <c:out value="${rw.codigo()}"/> (<c:out value="${rw.unidadNegocio()}"/>) - <c:out value="${rw.origen()}"/> → <c:out value="${rw.destino()}"/>
                        </option>
                    </c:forEach>
                </select>
                <a href="${pageContext.request.contextPath}/app/rutas" class="btn-accion primario-naranja" style="font-size: 13px;">
                    Ver todas las rutas y paraderos &rarr;
                </a>
            </div>
        </div>

        <svg id="mapaWikiRoutes"
             viewBox="0 0 760 360"
             data-color="<c:out value='${rutaDestacada.colorHex()}'/>"
             data-codigo="<c:out value='${rutaDestacada.codigo()}'/>"
             style="width: 100%; height: auto; max-height: 320px; background: #090d16; border-radius: 10px; border: 1px solid #1e293b; display: block;">
        </svg>

        <div id="detalleParaderoSeleccionado"
             style="margin-top: 12px; padding: 10px 14px; background: #1e293b; border-radius: 8px; font-size: 13px; color: #e2e8f0;">
            Seleccione un nodo del trazo para consultar sus coordenadas GPS y comprobar el punto en WikiRoutes.
        </div>

        <!-- Nodos de datos ocultos para el renderizador SVG del Centro de Control -->
        <ul style="display: none;">
            <c:forEach var="p" items="${rutaDestacada.paraderosIda()}">
                <li class="paradero-wiki-item"
                    data-orden="<c:out value='${p.orden()}'/>"
                    data-nombre="<c:out value='${p.nombre()}'/>"
                    data-lat="<c:out value='${p.latitud()}'/>"
                    data-lon="<c:out value='${p.longitud()}'/>"
                    data-url="<c:out value='${p.urlPuntoWikiRoutes()}'/>"></li>
            </c:forEach>
        </ul>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/rutas-wikiroutes.js"></script>
</body>
</html>
