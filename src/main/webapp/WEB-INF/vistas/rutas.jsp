<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Rutas y Paraderos (WikiRoutes)</title>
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
                <span class="sit-brand-subtitle">Red Oficial de Rutas y Paraderos · Cartografía WikiRoutes Arequipa</span>
            </span>
        </a>
        <nav class="sit-nav">
            <a href="${pageContext.request.contextPath}/app/dashboard">Inicio</a>
            <c:if test="${rolUsuario ne 'PERSONAL_CONTROL'}">
                <a href="${pageContext.request.contextPath}/app/emision">Emisión</a>
                <a href="${pageContext.request.contextPath}/app/recargas">Recargas</a>
                <a href="${pageContext.request.contextPath}/app/lector">Lector</a>
            </c:if>
            <a href="${pageContext.request.contextPath}/app/tarjetas">Tarjetas</a>
            <a href="${pageContext.request.contextPath}/app/rutas" class="activo">Rutas SIT</a>
        </nav>
    </div>
</header>

<div class="container wide">
    <div class="page-header">
        <div class="page-title-group">
            <h1><span class="title-accent"></span>Rutas y Paraderos del SIT Arequipa</h1>
            <p class="sub">Trazos, unidades de negocio (C-1 a C-11) y puntos de parada georreferenciados extraídos de WikiRoutes Arequipa.</p>
        </div>
        <div style="display: flex; gap: 8px; flex-wrap: wrap; align-items: center;">
            <a href="${pageContext.request.contextPath}/app/dashboard" class="link-volver">&larr; Centro de Control</a>
            <a href="<c:out value='${rutaSeleccionada.urlRutaWikiRoutes()}'/>" target="_blank" rel="noopener" class="btn-accion primario-azul">
                🌐 Ver Ruta <c:out value="${rutaSeleccionada.codigo()}"/> en WikiRoutes
            </a>
        </div>
    </div>

    <!-- 1. SELECTOR DE LÍNEAS DEL SIT AREQUIPA -->
    <div style="display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 18px;">
        <c:forEach var="r" items="${todasLasRutas}">
            <a href="${pageContext.request.contextPath}/app/rutas?id=${r.idRutaSit()}"
               class="link-volver"
               style="${r.idRutaSit() == rutaSeleccionada.idRutaSit() ? 'background: var(--sit-blue); color: #fff; border-color: var(--sit-blue);' : ''}">
                <strong><c:out value="${r.codigo()}"/></strong>
                <span style="font-size: 11.5px; opacity: 0.85;">(<c:out value="${r.unidadNegocio()}"/> · <c:out value="${r.tipoRuta()}"/>)</span>
            </a>
        </c:forEach>
    </div>

    <!-- 2. RESUMEN DE LA RUTA SELECCIONADA -->
    <div class="tarifas-strip" style="margin-bottom: 18px;">
        <div class="tarifa-pill">
            <small>Línea / Unidad de Negocio</small>
            <strong style="color: var(--sit-blue);"><c:out value="${rutaSeleccionada.codigo()}"/> · Cuenca <c:out value="${rutaSeleccionada.unidadNegocio()}"/></strong>
        </div>
        <div class="tarifa-pill">
            <small>Concesionario Autorizado MPA</small>
            <strong style="font-size: 14px;"><c:out value="${rutaSeleccionada.concesionario()}"/></strong>
        </div>
        <div class="tarifa-pill">
            <small>Recorrido &amp; Frecuencia</small>
            <strong style="color: var(--sit-orange-dark);"><c:out value="${rutaSeleccionada.distanciaKm()}"/> km · <c:out value="${rutaSeleccionada.frecuencia()}"/></strong>
        </div>
        <div class="tarifa-pill">
            <small>Tarifa Base &amp; Horario</small>
            <strong style="color: var(--sit-green-dark);">S/ <c:out value="${rutaSeleccionada.tarifaBase()}"/> (<c:out value="${rutaSeleccionada.horario()}"/>)</strong>
        </div>
    </div>

    <!-- 3. MAPA INTERACTIVO GEORREFERENCIADO (WIKIROUTES AREQUIPA) -->
    <div style="background: #0f172a; border-radius: 14px; padding: 18px; margin-bottom: 20px; color: #f8fafc; border: 1px solid #1e293b;">
        <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; margin-bottom: 12px;">
            <div>
                <span style="display: inline-block; padding: 4px 10px; border-radius: 999px; background: #10b981; color: #052e16; font-weight: 700; font-size: 12px; margin-right: 8px;">
                    <c:out value="${rutaSeleccionada.codigo()}"/> · <c:out value="${rutaSeleccionada.tipoRuta()}"/>
                </span>
                <strong style="font-size: 15px;"><c:out value="${rutaSeleccionada.origen()}"/> &rarr; <c:out value="${rutaSeleccionada.destino()}"/></strong>
            </div>
            <div style="display: flex; gap: 8px;">
                <a href="${pageContext.request.contextPath}/app/rutas?id=${rutaSeleccionada.idRutaSit()}&sentido=ida"
                   class="link-volver"
                   style="${sentidoActual eq 'ida' ? 'background: #2563eb; color: #fff; border-color: #2563eb;' : 'background: #1e293b; color: #cbd5e1; border-color: #334155;'}">
                    Sentido Ida (<c:out value="${rutaSeleccionada.paraderosIda().size()}"/> paradas)
                </a>
                <a href="${pageContext.request.contextPath}/app/rutas?id=${rutaSeleccionada.idRutaSit()}&sentido=vuelta"
                   class="link-volver"
                   style="${sentidoActual eq 'vuelta' ? 'background: #2563eb; color: #fff; border-color: #2563eb;' : 'background: #1e293b; color: #cbd5e1; border-color: #334155;'}">
                    Sentido Retorno (<c:out value="${rutaSeleccionada.paraderosVuelta().size()}"/> paradas)
                </a>
            </div>
        </div>

        <svg id="mapaWikiRoutes"
             viewBox="0 0 760 360"
             data-color="<c:out value='${rutaSeleccionada.colorHex()}'/>"
             data-codigo="<c:out value='${rutaSeleccionada.codigo()}'/>"
             style="width: 100%; height: auto; max-height: 360px; background: #090d16; border-radius: 10px; border: 1px solid #1e293b; display: block;">
        </svg>

        <div id="detalleParaderoSeleccionado"
             style="margin-top: 12px; padding: 10px 14px; background: #1e293b; border-radius: 8px; font-size: 13.5px; color: #e2e8f0;">
            Seleccione cualquier paradero en el trazo o en la tabla inferior para comprobar sus coordenadas exactas en WikiRoutes.
        </div>
    </div>

    <!-- 4. LISTADO DE PARADEROS GEORREFERENCIADOS DE LA RUTA -->
    <div class="buscador-wrap">
        <span style="font-size: 13.5px; font-weight: 600; color: var(--text-secondary);">
            Paraderos de la Ruta <c:out value="${rutaSeleccionada.codigo()}"/> (<c:out value="${paraderosActivos.size()}"/> puntos extraídos de WikiRoutes)
        </span>
        <input type="text" id="filtroParaderosWiki" placeholder="🔍 Filtrar paradero por nombre o avenida...">
    </div>

    <div class="table-wrap" style="margin-bottom: 28px;">
        <table>
            <thead>
                <tr>
                    <th>Orden</th>
                    <th>Nombre del Paradero (SIT Arequipa)</th>
                    <th>Latitud (WGS84)</th>
                    <th>Longitud (WGS84)</th>
                    <th style="text-align: right;">Comprobar Punto en WikiRoutes</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="p" items="${paraderosActivos}">
                    <tr class="paradero-wiki-item"
                        data-orden="<c:out value='${p.orden()}'/>"
                        data-nombre="<c:out value='${p.nombre()}'/>"
                        data-lat="<c:out value='${p.latitud()}'/>"
                        data-lon="<c:out value='${p.longitud()}'/>"
                        data-url="<c:out value='${p.urlPuntoWikiRoutes()}'/>"
                        style="cursor: pointer;">
                        <td><span class="uid-chip">#<c:out value="${p.orden()}"/></span></td>
                        <td><strong><c:out value="${p.nombre()}"/></strong></td>
                        <td><c:out value="${p.latitud()}"/></td>
                        <td><c:out value="${p.longitud()}"/></td>
                        <td style="text-align: right;">
                            <a href="<c:out value='${p.urlPuntoWikiRoutes()}'/>" target="_blank" rel="noopener" class="link-volver">
                                📍 Ver en Mapa WikiRoutes
                            </a>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>

    <!-- 5. DIRECTORIO DE LAS 11 UNIDADES DE NEGOCIO (CUENCAS C-1 A C-11) EXTRAÍDO DE WIKIROUTES -->
    <div class="page-header" style="margin-top: 24px;">
        <div class="page-title-group">
            <h2 style="margin: 0; font-size: 19px;">Unidades de Negocio del SIT Arequipa (79 Rutas Activas en WikiRoutes)</h2>
            <p class="sub">Consolidado de empresas concesionarias y líneas troncales, estructurantes y alimentadoras de Arequipa.</p>
        </div>
    </div>
    <div class="table-wrap">
        <table>
            <thead>
                <tr>
                    <th>Cuenca</th>
                    <th>Concesionario Autorizado</th>
                    <th>Tipo de Servicio</th>
                    <th>Rutas</th>
                    <th>Líneas Registradas en WikiRoutes</th>
                    <th>Cobertura Distrital en Arequipa</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="cu" items="${cuencasWiki}">
                    <tr>
                        <td><span class="uid-chip"><c:out value="${cu.codigoCuenca()}"/></span></td>
                        <td><strong><c:out value="${cu.concesionario()}"/></strong></td>
                        <td><c:out value="${cu.tipoServicio()}"/></td>
                        <td><strong><c:out value="${cu.totalRutasActivas()}"/></strong></td>
                        <td><c:out value="${cu.codigosRutas()}"/></td>
                        <td><c:out value="${cu.coberturaDistrital()}"/></td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/rutas-wikiroutes.js"></script>
</body>
</html>
