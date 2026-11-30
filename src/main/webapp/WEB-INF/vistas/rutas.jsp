<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Smart Bus Arequipa - Rutas del SIT Arequipa</title>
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
                <span class="sit-brand-subtitle">Smart Bus · Rutas y Consorcios de Arequipa</span>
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
    <!-- MÓDULO CARTOGRÁFICO INTERACTIVO SMART BUS AREQUIPA (TEMA CLARO + 12 CONSORCIOS + 241 RUTAS) -->
    <div class="sb-shell sb-fullscreen">
        <!-- Barra superior blanca: Smart Bus | Buscar | Rutas | ⚡ Ver Todo -->
        <div class="sb-topbar">
            <div class="sb-topbar-center">
                <div class="sb-logo-group" id="sbLogoBtn" title="Ver lista de consorcios y rutas de Arequipa">
                    <span class="sb-logo-circle">🚌</span>
                    <span class="sb-logo-title">Smart Bus</span>
                </div>

                <button type="button" class="sb-tab-pill" id="sbTabBuscar">Buscar</button>
                <button type="button" class="sb-tab-pill activo" id="sbTabRutas">Rutas</button>
                <button type="button" class="sb-tab-pill ver-todo" id="sbTabVerTodo">⚡ Ver Todo</button>

                <!-- Píldora de ruta seleccionada (ej. [Bus C2] • Cettar) -->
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

        <!-- Mapa callejero claro de Arequipa -->
        <div id="sbMapCanvas"
             class="sb-map-canvas"
             data-context-path="${pageContext.request.contextPath}"></div>

        <!-- Tarjeta flotante central blanca (Buscar / Rutas por Consorcio C2..C11 / Ver Todo 241 líneas) -->
        <div class="sb-floating-modal" id="sbFloatingModal">
            <!-- VISTA 1: BUSCAR (Origen -> Destino) -->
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

            <!-- VISTA 2: RUTAS (Acordeón de Consorcios C2 Cono Norte .. C11 Cotum con sus buses por colores) -->
            <div id="sbViewRutas" class="sb-modal-scroll">
                <div id="sbAgenciesContainer" style="display: flex; flex-direction: column; gap: 10px;"></div>
            </div>

            <!-- VISTA 3: VER TODO (Buscador entre las 241 líneas de Arequipa) -->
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

        <!-- Panel lateral izquierdo con resultados de búsqueda Origen -> Destino -->
        <div class="sb-results-drawer" id="sbResultsDrawer">
            <div class="sb-results-header">
                <h3 id="sbResultsCountTitle">12 rutas encontradas</h3>
                <button type="button" class="sb-results-close" id="sbResultsCloseBtn" title="Cerrar resultados">&times;</button>
            </div>
            <div class="sb-results-list" id="sbResultsList"></div>
        </div>

        <!-- Tarjeta flotante inferior izquierda con resumen de la ruta activa -->
        <div class="sb-route-info-toast" id="sbRouteToast">
            <img src="" alt="" id="sbToastBusImg" style="height: 36px; width: auto; object-fit: contain;">
            <div style="min-width: 0;">
                <div id="sbToastRouteTitle" style="font-size: 14px; font-weight: 800; color: #0f172a;">C2 (Cono Norte)</div>
                <div id="sbToastRouteSub" style="font-size: 12.5px; color: #475569; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 310px;"></div>
            </div>
            <span id="sbToastStopsBadge" class="badge general" style="white-space: nowrap;">51 paradas</span>
        </div>

        <!-- Controles de zoom inferiores derechos (+ / - / centrar) -->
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
