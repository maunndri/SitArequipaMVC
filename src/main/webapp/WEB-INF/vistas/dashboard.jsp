<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SIT Arequipa - Centro de control</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/leaflet.css">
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
            <p class="sub">Seleccione un módulo operativo de emisión, recarga, validación, rutas o liquidación.</p>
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
                <span class="menu-card-title">Rutas y Consorcios Smart Bus</span>
                <span class="menu-card-desc">Mapa claro de Arequipa con los consorcios C2 a C11 y sus 241 rutas por colores.</span>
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

    <!-- MAPA INTERACTIVO SMART BUS AREQUIPA INTEGRADO EN EL CENTRO DE CONTROL -->
    <div class="sb-shell" style="margin-top: 24px;">
        <div class="sb-topbar">
            <div class="sb-topbar-center">
                <div class="sb-logo-group" id="sbLogoBtn" title="Ver lista de consorcios y rutas de Arequipa">
                    <span class="sb-logo-circle">🚌</span>
                    <span class="sb-logo-title">Smart Bus</span>
                </div>

                <button type="button" class="sb-tab-pill" id="sbTabBuscar">Buscar</button>
                <button type="button" class="sb-tab-pill activo" id="sbTabRutas">Rutas</button>
                <button type="button" class="sb-tab-pill ver-todo" id="sbTabVerTodo">⚡ Ver Todo</button>

                <div class="sb-selected-route-bar" id="sbSelectedRouteBar">
                    <img src="" alt="" class="sb-selected-bus-img" id="sbSelectedBusImg">
                    <span class="sb-selected-pill" id="sbSelectedPill" title="Clic para desplegar/ocultar lista de rutas">
                        <span class="sb-color-dot" id="sbSelectedDot"></span>
                        <span id="sbSelectedName">Cettar</span>
                    </span>
                </div>
            </div>

            <div class="sb-topbar-right">
                <button type="button" class="sb-lines-toggle" id="sbLinesToggleBtn">
                    <span id="sbLinesToggleText">241 líneas</span>
                    <span>⌄</span>
                </button>
            </div>
        </div>

        <div id="sbMapCanvas"
             class="sb-map-canvas"
             data-context-path="${pageContext.request.contextPath}"></div>

        <div class="sb-floating-modal" id="sbFloatingModal">
            <!-- VISTA 1: BUSCAR -->
            <div id="sbViewBuscar" style="display: none;">
                <div class="sb-search-box">
                    <div class="sb-search-inputs">
                        <div class="sb-input-pill">
                            <span class="sb-dot-origin"></span>
                            <input type="text"
                                   id="sbInputOrigin"
                                   list="sbArequipaPlaces"
                                   placeholder="Origen (ej. Aeropuerto, Plaza de Armas)"
                                   value="Aeropuerto Internacional Alfredo Rodríguez Ballón">
                            <button type="button" class="sb-pin-btn" id="sbPinOrigin" title="Seleccionar origen en el mapa">📍</button>
                        </div>
                        <div class="sb-input-pill">
                            <span class="sb-dot-dest"></span>
                            <input type="text"
                                   id="sbInputDest"
                                   list="sbArequipaPlaces"
                                   placeholder="Destino (ej. Mall Plaza Cayma, UNSA)"
                                   value="Mall Plaza Cayma, Av. Ejército">
                            <button type="button" class="sb-pin-btn" id="sbPinDest" title="Seleccionar destino en el mapa">📍</button>
                        </div>
                    </div>
                    <datalist id="sbArequipaPlaces">
                        <option value="Plaza de Armas de Arequipa, Cercado"></option>
                        <option value="Aeropuerto Internacional Alfredo Rodríguez Ballón, Cerro Colorado"></option>
                        <option value="Terminal Terrestre de Arequipa, Jacobo Hunter"></option>
                        <option value="UNSA - Área de Ingenierías / Biomédicas, Av. Venezuela"></option>
                        <option value="Universidad Tecnológica del Perú (UTP), Av. Tacna y Arica"></option>
                        <option value="Mall Plaza Cayma, Av. Ejército"></option>
                        <option value="Mall Aventura Porongoche, Paucarpata"></option>
                        <option value="Parque Lambramani, José Luis Bustamante y Rivero"></option>
                        <option value="Hospital General Honorio Delgado, Av. Daniel Alcides Carrión"></option>
                        <option value="Hospital Goyeneche, Av. Goyeneche"></option>
                        <option value="Plataforma Comercial Andrés Avelino Cáceres, J.L.B. y Rivero"></option>
                        <option value="Terminal Pesquero Río Seco, Cono Norte"></option>
                        <option value="Plaza de Cayma, Cayma"></option>
                        <option value="Plaza de Yanahuara, Mirador de Yanahuara"></option>
                        <option value="Plaza de Characato, Characato"></option>
                        <option value="Molino de Sabandía, Sabandía"></option>
                        <option value="Plaza San Martín de Socabaya, Socabaya"></option>
                        <option value="Parque Mayta Cápac, Miraflores"></option>
                    </datalist>
                    <button type="button" class="sb-search-submit" id="sbSearchSubmit">Buscar rutas</button>
                </div>
            </div>

            <!-- VISTA 2: RUTAS POR CONSORCIO (C2..C11) -->
            <div id="sbViewRutas" class="sb-modal-scroll">
                <div id="sbAgenciesContainer" style="display: flex; flex-direction: column; gap: 10px;"></div>
            </div>

            <!-- VISTA 3: VER TODO (241 LÍNEAS) -->
            <div id="sbViewVerTodo" style="display: none; flex-direction: column; overflow: hidden; max-height: 545px;">
                <div class="sb-all-filter-bar">
                    <input type="text"
                           id="sbAllFilterInput"
                           class="sb-all-filter-input"
                           placeholder="Buscar entre 241 líneas (ej. Enace, Cettar, Cayma, C2, C3...)">
                </div>
                <div id="sbAllLinesContainer" class="sb-modal-scroll" style="padding-top: 6px;"></div>
            </div>
        </div>

        <div class="sb-results-drawer" id="sbResultsDrawer">
            <div class="sb-results-header">
                <h3 id="sbResultsCountTitle">12 rutas encontradas</h3>
                <button type="button" class="sb-results-close" id="sbResultsCloseBtn" title="Cerrar resultados">&times;</button>
            </div>
            <div class="sb-results-list" id="sbResultsList"></div>
        </div>

        <div class="sb-route-info-toast" id="sbRouteToast">
            <img src="" alt="" id="sbToastBusImg" style="height: 36px; width: auto; object-fit: contain;">
            <div style="min-width: 0;">
                <div id="sbToastRouteTitle" style="font-size: 14px; font-weight: 800; color: #0f172a;">C2 (Cono Norte)</div>
                <div id="sbToastRouteSub" style="font-size: 12.5px; color: #475569; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 310px;"></div>
            </div>
            <span id="sbToastStopsBadge" class="badge general" style="white-space: nowrap;">51 paradas</span>
        </div>

        <div class="sb-zoom-controls">
            <button type="button" class="sb-zoom-btn" id="sbZoomIn" title="Acercar">+</button>
            <button type="button" class="sb-zoom-btn" id="sbZoomOut" title="Alejar">&minus;</button>
            <button type="button" class="sb-zoom-btn" id="sbCenterMap" title="Centrar mapa de Arequipa">◎</button>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/js/leaflet.js"></script>
<script src="${pageContext.request.contextPath}/js/smartbus-data.js"></script>
<script src="${pageContext.request.contextPath}/js/smartbus-arequipa.js"></script>
</body>
</html>
