/**
 * Módulo Cartográfico Interactivo Smart Bus Arequipa (https://smartbus.app/pe/arequipa/c2)
 * - Mapa callejero claro de Arequipa (OpenStreetMap sin bloqueo de API Key)
 * - 3 Pestañas idénticas a Smart Bus:
 *   1. Buscar (Origen -> Destino, selección de puntos en el mapa o lugares de Arequipa y cálculo de rutas sugeridas)
 *   2. Rutas (Acordeón de los 12 Consorcios C2..C11 con sus buses reales por colores y sus rutas desplegables)
 *   3. Ver Todo (Superposición de las 241 líneas en el mapa con sus colores oficiales y buscador "Buscar entre 241 líneas...")
 */
(function () {
    'use strict';

    var AGENCIES = window.SMARTBUS_AREQUIPA_AGENCIES || [];
    var ROUTES = window.SMARTBUS_AREQUIPA_ROUTES || [];
    if (!ROUTES.length) {
        return;
    }

    var mapEl = document.getElementById('sbMapCanvas');
    if (!mapEl || typeof L === 'undefined') {
        return;
    }

    var contextPath = mapEl.getAttribute('data-context-path') || '';

    // Elementos de la barra superior
    var tabBuscar = document.getElementById('sbTabBuscar');
    var tabRutas = document.getElementById('sbTabRutas');
    var tabVerTodo = document.getElementById('sbTabVerTodo');
    var logoBtn = document.getElementById('sbLogoBtn');
    var selectedBar = document.getElementById('sbSelectedRouteBar');
    var selectedBusImg = document.getElementById('sbSelectedBusImg');
    var selectedDot = document.getElementById('sbSelectedDot');
    var selectedName = document.getElementById('sbSelectedName');
    var selectedPill = document.getElementById('sbSelectedPill');
    var linesToggleBtn = document.getElementById('sbLinesToggleBtn');
    var linesToggleText = document.getElementById('sbLinesToggleText');

    // Modales y paneles flotantes
    var floatingModal = document.getElementById('sbFloatingModal');
    var viewBuscar = document.getElementById('sbViewBuscar');
    var viewRutas = document.getElementById('sbViewRutas');
    var viewVerTodo = document.getElementById('sbViewVerTodo');
    var agenciesContainer = document.getElementById('sbAgenciesContainer');
    var allLinesContainer = document.getElementById('sbAllLinesContainer');
    var allFilterInput = document.getElementById('sbAllFilterInput');

    // Buscador Origen -> Destino
    var inputOrigin = document.getElementById('sbInputOrigin');
    var inputDest = document.getElementById('sbInputDest');
    var btnPinOrigin = document.getElementById('sbPinOrigin');
    var btnPinDest = document.getElementById('sbPinDest');
    var btnSearchSubmit = document.getElementById('sbSearchSubmit');
    var resultsDrawer = document.getElementById('sbResultsDrawer');
    var resultsCountTitle = document.getElementById('sbResultsCountTitle');
    var resultsList = document.getElementById('sbResultsList');
    var resultsCloseBtn = document.getElementById('sbResultsCloseBtn');

    // Toast inferior de ruta activa
    var routeToast = document.getElementById('sbRouteToast');
    var toastBusImg = document.getElementById('sbToastBusImg');
    var toastRouteTitle = document.getElementById('sbToastRouteTitle');
    var toastRouteSub = document.getElementById('sbToastRouteSub');
    var toastStopsBadge = document.getElementById('sbToastStopsBadge');

    // Controles de zoom
    var btnZoomIn = document.getElementById('sbZoomIn');
    var btnZoomOut = document.getElementById('sbZoomOut');
    var btnCenterMap = document.getElementById('sbCenterMap');

    // Lugares frecuentes de Arequipa para autocompletado instantáneo y preciso
    var LUGARES_AREQUIPA = [
        { name: 'Plaza de Armas de Arequipa, Cercado', lat: -16.39889, lng: -71.53694 },
        { name: 'Aeropuerto Internacional Alfredo Rodríguez Ballón, Cerro Colorado', lat: -16.34111, lng: -71.56611 },
        { name: 'Terminal Terrestre de Arequipa, Jacobo Hunter', lat: -16.42218, lng: -71.54370 },
        { name: 'UNSA - Área de Ingenierías / Biomédicas, Av. Venezuela', lat: -16.40415, lng: -71.52451 },
        { name: 'Universidad Tecnológica del Perú (UTP), Av. Tacna y Arica', lat: -16.40462, lng: -71.54132 },
        { name: 'Mall Plaza Cayma, Av. Ejército', lat: -16.39043, lng: -71.54585 },
        { name: 'Mall Aventura Porongoche, Paucarpata', lat: -16.41736, lng: -71.51572 },
        { name: 'Parque Lambramani, José Luis Bustamante y Rivero', lat: -16.41120, lng: -71.52153 },
        { name: 'Hospital General Honorio Delgado, Av. Daniel Alcides Carrión', lat: -16.41558, lng: -71.53401 },
        { name: 'Hospital Goyeneche, Av. Goyeneche', lat: -16.39943, lng: -71.52845 },
        { name: 'Plataforma Comercial Andrés Avelino Cáceres, J.L.B. y Rivero', lat: -16.42511, lng: -71.53332 },
        { name: 'Terminal Pesquero Río Seco, Cono Norte', lat: -16.34298, lng: -71.57861 },
        { name: 'Plaza de Cayma, Cayma', lat: -16.36521, lng: -71.54518 },
        { name: 'Plaza de Yanahuara, Mirador de Yanahuara', lat: -16.38732, lng: -71.54198 },
        { name: 'Plaza de Characato, Characato', lat: -16.46837, lng: -71.48435 },
        { name: 'Molino de Sabandía, Sabandía', lat: -16.45732, lng: -71.49385 },
        { name: 'Plaza San Martín de Socabaya, Socabaya', lat: -16.44029, lng: -71.52954 },
        { name: 'Parque Mayta Cápac, Miraflores', lat: -16.39431, lng: -71.52132 }
    ];

    // 1. Inicializar Mapa Claro de Arequipa con Canvas Renderer de alto rendimiento (para las 241 rutas)
    var canvasRenderer = L.canvas({ padding: 0.5 });
    var map = L.map('sbMapCanvas', {
        center: [-16.3989, -71.5369],
        zoom: 13,
        zoomControl: false,
        preferCanvas: true,
        renderer: canvasRenderer
    });

    // Mosaicos claros oficiales de OpenStreetMap (0 API Key requerida, 100% callejero claro)
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener">OpenStreetMap</a> &middot; Smart Bus SIT Arequipa'
    }).addTo(map);

    var routesLayerGroup = L.layerGroup().addTo(map);
    var stopsLayerGroup = L.layerGroup().addTo(map);
    var searchLayerGroup = L.layerGroup().addTo(map);

    var state = {
        activeTab: 'rutas',      // 'buscar' | 'rutas' | 'vertodo'
        modalOpen: true,
        expandedAgencyId: null,  // ID del consorcio desplegado en Rutas
        selectedRoute: null,     // Ruta seleccionada actualmente
        pickingMode: null,       // 'origin' | 'dest' | null
        originPoint: { lat: -16.34111, lng: -71.56611, label: 'Aeropuerto Internacional Alfredo Rodríguez Ballón' },
        destPoint: { lat: -16.39043, lng: -71.54585, label: 'Mall Plaza Cayma, Av. Ejército' },
        originMarker: null,
        destMarker: null
    };

    // Índices rápidos
    var routesByAgency = {};
    var routeById = {};
    var agencyById = {};

    AGENCIES.forEach(function (ag) {
        agencyById[ag.id] = ag;
        routesByAgency[ag.id] = [];
    });

    ROUTES.forEach(function (r) {
        routeById[r.id] = r;
        if (!routesByAgency[r.agencyId]) {
            routesByAgency[r.agencyId] = [];
        }
        routesByAgency[r.agencyId].push(r);
    });

    function getBusImgUrl(imgName) {
        if (!imgName) {
            return '';
        }
        return contextPath + '/img/smartbus/' + imgName;
    }

    // 2. Renderizar el acordeón de Consorcios C2..C11 en la pestaña "Rutas" (idéntico a la captura de Smart Bus)
    function renderAgenciesAccordion() {
        if (!agenciesContainer) return;
        agenciesContainer.innerHTML = '';

        AGENCIES.forEach(function (ag) {
            var agRoutes = routesByAgency[ag.id] || [];
            var isOpen = state.expandedAgencyId === ag.id;

            var card = document.createElement('div');
            card.className = 'sb-agency-card' + (isOpen ? ' abierto' : '');
            card.setAttribute('data-agency-id', ag.id);

            var headerBtn = document.createElement('button');
            headerBtn.type = 'button';
            headerBtn.className = 'sb-agency-header';

            var leftDiv = document.createElement('div');
            leftDiv.className = 'sb-agency-left';

            if (ag.img) {
                var img = document.createElement('img');
                img.className = 'sb-bus-thumb';
                img.src = getBusImgUrl(ag.img);
                img.alt = ag.code + ' ' + ag.name;
                leftDiv.appendChild(img);
            } else {
                var fallback = document.createElement('span');
                fallback.className = 'sb-bus-svg-fallback';
                fallback.textContent = '🚌';
                leftDiv.appendChild(fallback);
            }

            var titlesDiv = document.createElement('div');
            titlesDiv.className = 'sb-agency-titles';

            var codeSpan = document.createElement('span');
            codeSpan.className = 'sb-agency-code';
            codeSpan.textContent = ag.code;

            var nameSpan = document.createElement('span');
            nameSpan.className = 'sb-agency-name';
            nameSpan.textContent = ag.name;

            titlesDiv.appendChild(codeSpan);
            titlesDiv.appendChild(nameSpan);
            leftDiv.appendChild(titlesDiv);

            var rightDiv = document.createElement('div');
            rightDiv.className = 'sb-agency-right';

            var countSpan = document.createElement('span');
            countSpan.textContent = agRoutes.length + ' rutas';

            var chevSpan = document.createElement('span');
            chevSpan.className = 'sb-chevron';
            chevSpan.textContent = '⌄';

            rightDiv.appendChild(countSpan);
            rightDiv.appendChild(chevSpan);

            headerBtn.appendChild(leftDiv);
            headerBtn.appendChild(rightDiv);

            headerBtn.addEventListener('click', function () {
                if (state.expandedAgencyId === ag.id) {
                    state.expandedAgencyId = null;
                } else {
                    state.expandedAgencyId = ag.id;
                }
                renderAgenciesAccordion();
            });

            var routesListDiv = document.createElement('div');
            routesListDiv.className = 'sb-agency-routes';

            if (isOpen) {
                agRoutes.forEach(function (r) {
                    routesListDiv.appendChild(createRouteRowElement(r, false));
                });
            }

            card.appendChild(headerBtn);
            card.appendChild(routesListDiv);
            agenciesContainer.appendChild(card);
        });
    }

    function createRouteRowElement(r, compactBadge) {
        var btn = document.createElement('button');
        btn.type = 'button';
        var isSelected = state.selectedRoute && state.selectedRoute.id === r.id;
        btn.className = 'sb-route-row' + (isSelected ? ' activa' : '');

        var left = document.createElement('div');
        left.className = 'sb-route-row-left';

        var dot = document.createElement('span');
        dot.className = 'sb-color-dot';
        dot.style.backgroundColor = r.color || '#cbd5e1';

        var texts = document.createElement('div');
        texts.className = 'sb-route-texts';

        var shortSpan = document.createElement('span');
        shortSpan.className = 'sb-route-short';
        shortSpan.textContent = r.shortName;

        var longSpan = document.createElement('span');
        longSpan.className = 'sb-route-long';
        longSpan.textContent = r.longName;

        texts.appendChild(shortSpan);
        texts.appendChild(longSpan);
        left.appendChild(dot);
        left.appendChild(texts);

        var stopsBadge = document.createElement('span');
        stopsBadge.className = 'sb-route-stops-badge';
        stopsBadge.textContent = compactBadge ? (r.stopsCount + 'p') : (r.stopsCount + ' paradas');

        btn.appendChild(left);
        btn.appendChild(stopsBadge);

        btn.addEventListener('click', function () {
            selectSingleRoute(r);
        });

        return btn;
    }

    // 3. Seleccionar una ruta y trazar su recorrido completo en el mapa claro (idéntico a step_10.png)
    function selectSingleRoute(route) {
        if (!route) return;
        state.selectedRoute = route;
        state.modalOpen = false;
        floatingModal.classList.add('oculto');
        if (resultsDrawer) resultsDrawer.classList.remove('visible');

        routesLayerGroup.clearLayers();
        stopsLayerGroup.clearLayers();
        searchLayerGroup.clearLayers();

        // Actualizar barra superior con el bus del consorcio y la píldora de la ruta
        if (selectedBar) {
            selectedBar.style.display = 'inline-flex';
            if (route.img && selectedBusImg) {
                selectedBusImg.src = getBusImgUrl(route.img);
                selectedBusImg.style.display = 'inline-block';
            } else if (selectedBusImg) {
                selectedBusImg.style.display = 'none';
            }
            if (selectedDot) {
                selectedDot.style.backgroundColor = route.color || '#94a3b8';
            }
            if (selectedName) {
                selectedName.textContent = route.shortName;
            }
        }
        if (linesToggleBtn) {
            linesToggleBtn.style.display = 'inline-flex';
            linesToggleText.textContent = route.agencyCode + ' · ' + route.shortName;
        }

        // Actualizar tarjeta flotante inferior con información de la ruta seleccionada
        if (routeToast) {
            routeToast.classList.add('visible');
            if (toastBusImg) {
                if (route.img) {
                    toastBusImg.src = getBusImgUrl(route.img);
                    toastBusImg.style.display = 'block';
                } else {
                    toastBusImg.style.display = 'none';
                }
            }
            if (toastRouteTitle) {
                toastRouteTitle.textContent = route.agencyCode + ' (' + route.agencyName + ') — Ruta ' + route.shortName;
            }
            if (toastRouteSub) {
                toastRouteSub.textContent = route.longName;
            }
            if (toastStopsBadge) {
                toastStopsBadge.textContent = route.stopsCount + ' paradas';
            }
        }

        // Dibujar borde exterior contrastante + línea interior del color oficial del consorcio
        var coords = route.geometry || [];
        if (coords.length > 1) {
            var outerColor = route.color === '#DBD9D1' || route.color === '#FEDD00' ? '#475569' : '#0f172a';
            var innerColor = route.color || '#3b82f6';

            var outerLine = L.polyline(coords, {
                color: outerColor,
                weight: 8,
                opacity: 0.72,
                lineCap: 'round',
                lineJoin: 'round'
            }).addTo(routesLayerGroup);

            var innerLine = L.polyline(coords, {
                color: innerColor,
                weight: 5,
                opacity: 1,
                lineCap: 'round',
                lineJoin: 'round'
            }).addTo(routesLayerGroup);

            innerLine.bindPopup(
                '<strong>' + escapeHtml(route.agencyFullName) + '</strong><br>' +
                '<span>' + escapeHtml(route.longName) + '</span><br>' +
                '<small>' + route.stopsCount + ' paradas autorizadas</small>'
            );

            // Dibujar puntos de parada a lo largo del recorrido + marcador de Inicio y Fin
            var totalPts = coords.length;
            var numStops = Math.min(route.stopsCount || 30, totalPts);
            var step = Math.max(1, Math.floor((totalPts - 1) / Math.max(1, numStops - 1)));

            for (var i = 0; i < totalPts; i += step) {
                var pt = coords[i];
                var isStart = (i === 0);
                var isEnd = (i + step >= totalPts);
                var stopSeq = Math.floor(i / step) + 1;

                var marker = L.circleMarker(pt, {
                    radius: (isStart || isEnd) ? 6.5 : 4,
                    fillColor: isStart ? '#10b981' : (isEnd ? '#ef4444' : '#ffffff'),
                    color: (isStart || isEnd) ? '#ffffff' : (route.strokeColor || '#334155'),
                    weight: 2,
                    opacity: 1,
                    fillOpacity: 1
                }).addTo(stopsLayerGroup);

                var stopTitle = isStart
                    ? ('Inicio: ' + (route.origin || route.shortName))
                    : (isEnd ? ('Destino: ' + (route.destination || route.shortName)) : (route.shortName + ' - Parada ' + stopSeq));
                marker.bindPopup(
                    '<strong>' + escapeHtml(stopTitle) + '</strong><br>' +
                    '<small>' + escapeHtml(route.agencyFullName) + '</small>'
                );
            }

            map.fitBounds(outerLine.getBounds(), { padding: [42, 42] });
        }
    }

    // 4. Renderizar las 241 rutas simultáneamente en "Ver Todo" (idéntico a step_12.png y step_14.png)
    function activateVerTodo() {
        routesLayerGroup.clearLayers();
        stopsLayerGroup.clearLayers();
        searchLayerGroup.clearLayers();
        if (resultsDrawer) resultsDrawer.classList.remove('visible');
        if (routeToast) routeToast.classList.remove('visible');
        if (selectedBar) selectedBar.style.display = 'none';

        if (linesToggleBtn) {
            linesToggleBtn.style.display = 'inline-flex';
            linesToggleText.textContent = ROUTES.length + ' líneas';
        }

        var bounds = L.latLngBounds();
        ROUTES.forEach(function (r) {
            var coords = r.geometry || [];
            if (coords.length > 1) {
                var lineColor = r.strokeColor || r.color || '#3b82f6';
                var poly = L.polyline(coords, {
                    color: lineColor,
                    weight: 2.3,
                    opacity: 0.85
                }).addTo(routesLayerGroup);

                poly.on('click', function () {
                    selectSingleRoute(r);
                });

                bounds.extend(coords[0]);
                bounds.extend(coords[coords.length - 1]);
            }
        });

        if (bounds.isValid()) {
            map.fitBounds(bounds, { padding: [24, 24] });
        }

        renderAllLinesFilterList('');
    }

    function renderAllLinesFilterList(query) {
        if (!allLinesContainer) return;
        allLinesContainer.innerHTML = '';
        var q = (query || '').trim().toLowerCase();

        var filtered = ROUTES.filter(function (r) {
            if (!q) return true;
            return r.shortName.toLowerCase().indexOf(q) !== -1 ||
                   r.longName.toLowerCase().indexOf(q) !== -1 ||
                   r.agencyFullName.toLowerCase().indexOf(q) !== -1;
        });

        filtered.forEach(function (r) {
            allLinesContainer.appendChild(createRouteRowElement(r, true));
        });
    }

    // 5. Buscador de Rutas Punto A -> Punto B en la pestaña "Buscar" (idéntico a step_4.png y step_20.png)
    function haversineKm(lat1, lon1, lat2, lon2) {
        var R = 6371;
        var dLat = (lat2 - lat1) * Math.PI / 180;
        var dLon = (lon2 - lon1) * Math.PI / 180;
        var a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
                Math.sin(dLon / 2) * Math.sin(dLon / 2);
        return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    }

    function resolvePlaceFromText(text, fallbackPoint) {
        var q = (text || '').trim().toLowerCase();
        if (!q) return fallbackPoint;
        for (var i = 0; i < LUGARES_AREQUIPA.length; i++) {
            var p = LUGARES_AREQUIPA[i];
            if (p.name.toLowerCase().indexOf(q) !== -1 || q.indexOf(p.name.split(',')[0].toLowerCase()) !== -1) {
                return { lat: p.lat, lng: p.lng, label: p.name };
            }
        }
        return fallbackPoint;
    }

    function runOriginDestinationSearch() {
        state.originPoint = resolvePlaceFromText(inputOrigin ? inputOrigin.value : '', state.originPoint);
        state.destPoint = resolvePlaceFromText(inputDest ? inputDest.value : '', state.destPoint);

        // Evaluar las 241 rutas para encontrar las que pasan más cerca del Origen y luego del Destino
        var candidates = [];
        ROUTES.forEach(function (r) {
            var coords = r.geometry || [];
            if (coords.length < 2) return;

            var bestOrigIdx = 0;
            var bestOrigDist = Infinity;
            for (var i = 0; i < coords.length; i += 2) {
                var dO = haversineKm(state.originPoint.lat, state.originPoint.lng, coords[i][0], coords[i][1]);
                if (dO < bestOrigDist) {
                    bestOrigDist = dO;
                    bestOrigIdx = i;
                }
            }

            var bestDestIdx = bestOrigIdx;
            var bestDestDist = Infinity;
            for (var j = bestOrigIdx; j < coords.length; j += 2) {
                var dD = haversineKm(state.destPoint.lat, state.destPoint.lng, coords[j][0], coords[j][1]);
                if (dD < bestDestDist) {
                    bestDestDist = dD;
                    bestDestIdx = j;
                }
            }

            if (bestDestIdx > bestOrigIdx) {
                var totalWalkKm = bestOrigDist + bestDestDist;
                var segCoords = coords.slice(bestOrigIdx, bestDestIdx + 1);
                var transitKm = 0;
                for (var k = 1; k < segCoords.length; k++) {
                    transitKm += haversineKm(segCoords[k - 1][0], segCoords[k - 1][1], segCoords[k][0], segCoords[k][1]);
                }
                var durationMin = Math.max(8, Math.round((transitKm / 18) * 60 + (totalWalkKm / 4.5) * 60));
                candidates.push({
                    route: r,
                    walkOrigMeters: Math.max(40, Math.round(bestOrigDist * 1000)),
                    walkDestMeters: Math.max(50, Math.round(bestDestDist * 1000)),
                    totalWalkKm: totalWalkKm,
                    transitKm: Math.max(0.8, transitKm),
                    durationMin: durationMin,
                    segment: segCoords
                });
            }
        });

        candidates.sort(function (a, b) {
            return (a.totalWalkKm * 3 + a.transitKm * 0.25) - (b.totalWalkKm * 3 + b.transitKm * 0.25);
        });

        var topOptions = candidates.slice(0, 12);
        floatingModal.classList.add('oculto');
        state.modalOpen = false;

        if (resultsDrawer && resultsList) {
            resultsDrawer.classList.add('visible');
            if (resultsCountTitle) {
                resultsCountTitle.textContent = topOptions.length + ' rutas encontradas';
            }
            resultsList.innerHTML = '';

            topOptions.forEach(function (opt, idx) {
                var card = document.createElement('div');
                card.className = 'sb-option-card' + (idx === 0 ? ' activa' : '');

                var imgHtml = opt.route.img
                    ? '<img src="' + getBusImgUrl(opt.route.img) + '" alt="" style="height:26px;width:auto;object-fit:contain;">'
                    : '<span>🚌</span>';

                card.innerHTML =
                    '<div class="sb-option-top">' +
                        '<span>Opción ' + (idx + 1) + ' &nbsp;<strong>' + opt.durationMin + ' min</strong></span>' +
                        '<span>' + opt.transitKm.toFixed(1) + ' km</span>' +
                    '</div>' +
                    '<div style="display:flex;align-items:center;gap:10px;margin-bottom:8px;">' +
                        imgHtml +
                        '<span class="sb-selected-pill" style="padding:3px 10px;font-size:12.5px;">' +
                            '<span class="sb-color-dot" style="background:' + opt.route.color + ';"></span> ' +
                            escapeHtml(opt.route.shortName) +
                        '</span>' +
                    '</div>' +
                    '<div style="font-size:12px;color:#475569;line-height:1.6;">' +
                        '<div>🚶 Camina ' + opt.walkOrigMeters + 'm hacia el paradero</div>' +
                        '<div>🚌 <strong>' + escapeHtml(opt.route.shortName) + '</strong> Toma el bus ' + escapeHtml(opt.route.shortName) + ' - ' + escapeHtml(opt.route.agencyFullName) + '</div>' +
                        '<div>🚶 Camina ' + opt.walkDestMeters + 'm hacia tu destino</div>' +
                    '</div>';

                card.addEventListener('click', function () {
                    var allCards = resultsList.querySelectorAll('.sb-option-card');
                    allCards.forEach(function (c) { c.classList.remove('activa'); });
                    card.classList.add('activa');
                    drawSearchOptionOnMap(opt);
                });

                resultsList.appendChild(card);
            });

            if (topOptions.length > 0) {
                drawSearchOptionOnMap(topOptions[0]);
            }
        }
    }

    function drawSearchOptionOnMap(opt) {
        routesLayerGroup.clearLayers();
        stopsLayerGroup.clearLayers();
        searchLayerGroup.clearLayers();

        var seg = opt.segment && opt.segment.length > 1 ? opt.segment : opt.route.geometry;
        var boardPt = seg[0];
        var alightPt = seg[seg.length - 1];

        // Líneas punteadas de caminata
        L.polyline([[state.originPoint.lat, state.originPoint.lng], boardPt], {
            color: '#64748b',
            weight: 4,
            dashArray: '6, 8'
        }).addTo(searchLayerGroup);

        L.polyline([alightPt, [state.destPoint.lat, state.destPoint.lng]], {
            color: '#64748b',
            weight: 4,
            dashArray: '6, 8'
        }).addTo(searchLayerGroup);

        // Tramo en bus del color oficial del consorcio
        var outerLine = L.polyline(seg, {
            color: '#1e293b',
            weight: 9,
            opacity: 0.75
        }).addTo(searchLayerGroup);

        L.polyline(seg, {
            color: opt.route.color === '#FFFFFF' ? '#3b82f6' : opt.route.color,
            weight: 6,
            opacity: 1
        }).addTo(searchLayerGroup);

        // Marcador verde de Origen y rojo de Destino
        L.circleMarker([state.originPoint.lat, state.originPoint.lng], {
            radius: 8,
            fillColor: '#10b981',
            color: '#ffffff',
            weight: 3,
            fillOpacity: 1
        }).bindPopup('<strong>Origen:</strong> ' + escapeHtml(state.originPoint.label)).addTo(searchLayerGroup);

        L.circleMarker([state.destPoint.lat, state.destPoint.lng], {
            radius: 8,
            fillColor: '#ef4444',
            color: '#ffffff',
            weight: 3,
            fillOpacity: 1
        }).bindPopup('<strong>Destino:</strong> ' + escapeHtml(state.destPoint.label)).addTo(searchLayerGroup);

        map.fitBounds(outerLine.getBounds().extend([state.originPoint.lat, state.originPoint.lng]).extend([state.destPoint.lat, state.destPoint.lng]), {
            padding: [55, 55]
        });
    }

    // 6. Cambio entre las 3 pestañas superiores: Buscar | Rutas | Ver Todo
    function setActiveTab(tabName) {
        state.activeTab = tabName;
        state.modalOpen = true;
        floatingModal.classList.remove('oculto');

        if (tabBuscar) tabBuscar.classList.toggle('activo', tabName === 'buscar');
        if (tabRutas) tabRutas.classList.toggle('activo', tabName === 'rutas');
        if (tabVerTodo) tabVerTodo.classList.toggle('activo', tabName === 'vertodo');

        if (viewBuscar) viewBuscar.style.display = (tabName === 'buscar') ? 'block' : 'none';
        if (viewRutas) viewRutas.style.display = (tabName === 'rutas') ? 'flex' : 'none';
        if (viewVerTodo) viewVerTodo.style.display = (tabName === 'vertodo') ? 'flex' : 'none';

        if (tabName === 'rutas') {
            if (resultsDrawer) resultsDrawer.classList.remove('visible');
            renderAgenciesAccordion();
        } else if (tabName === 'vertodo') {
            activateVerTodo();
        }
    }

    function escapeHtml(str) {
        return String(str || '')
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    // Eventos de pestañas superiores
    if (tabBuscar) {
        tabBuscar.addEventListener('click', function () {
            setActiveTab('buscar');
        });
    }
    if (tabRutas) {
        tabRutas.addEventListener('click', function () {
            setActiveTab('rutas');
        });
    }
    if (tabVerTodo) {
        tabVerTodo.addEventListener('click', function () {
            if (state.activeTab === 'vertodo' && state.modalOpen) {
                state.modalOpen = false;
                floatingModal.classList.add('oculto');
            } else {
                setActiveTab('vertodo');
            }
        });
    }
    if (logoBtn) {
        logoBtn.addEventListener('click', function () {
            setActiveTab('rutas');
        });
    }
    if (selectedPill) {
        selectedPill.addEventListener('click', function () {
            state.modalOpen = !state.modalOpen;
            floatingModal.classList.toggle('oculto', !state.modalOpen);
        });
    }
    if (linesToggleBtn) {
        linesToggleBtn.addEventListener('click', function () {
            state.modalOpen = !state.modalOpen;
            floatingModal.classList.toggle('oculto', !state.modalOpen);
        });
    }

    // Buscador de las 241 líneas en "Ver Todo"
    if (allFilterInput) {
        allFilterInput.addEventListener('input', function () {
            renderAllLinesFilterList(allFilterInput.value);
        });
    }

    // Selección de Origen / Destino haciendo clic directamente sobre el mapa de Arequipa
    if (btnPinOrigin) {
        btnPinOrigin.addEventListener('click', function () {
            state.pickingMode = 'origin';
            floatingModal.classList.add('oculto');
            state.modalOpen = false;
        });
    }
    if (btnPinDest) {
        btnPinDest.addEventListener('click', function () {
            state.pickingMode = 'dest';
            floatingModal.classList.add('oculto');
            state.modalOpen = false;
        });
    }

    map.on('click', function (e) {
        if (state.pickingMode === 'origin') {
            state.originPoint = {
                lat: e.latlng.lat,
                lng: e.latlng.lng,
                label: 'Punto en mapa (' + e.latlng.lat.toFixed(4) + ', ' + e.latlng.lng.toFixed(4) + ')'
            };
            if (inputOrigin) inputOrigin.value = state.originPoint.label;
            state.pickingMode = null;
            floatingModal.classList.remove('oculto');
            state.modalOpen = true;
        } else if (state.pickingMode === 'dest') {
            state.destPoint = {
                lat: e.latlng.lat,
                lng: e.latlng.lng,
                label: 'Punto en mapa (' + e.latlng.lat.toFixed(4) + ', ' + e.latlng.lng.toFixed(4) + ')'
            };
            if (inputDest) inputDest.value = state.destPoint.label;
            state.pickingMode = null;
            floatingModal.classList.remove('oculto');
            state.modalOpen = true;
        }
    });

    if (btnSearchSubmit) {
        btnSearchSubmit.addEventListener('click', function () {
            runOriginDestinationSearch();
        });
    }
    if (resultsCloseBtn) {
        resultsCloseBtn.addEventListener('click', function () {
            if (resultsDrawer) resultsDrawer.classList.remove('visible');
            setActiveTab('buscar');
        });
    }

    // Controles de zoom (+ / - / centrar)
    if (btnZoomIn) {
        btnZoomIn.addEventListener('click', function () {
            map.zoomIn();
        });
    }
    if (btnZoomOut) {
        btnZoomOut.addEventListener('click', function () {
            map.zoomOut();
        });
    }
    if (btnCenterMap) {
        btnCenterMap.addEventListener('click', function () {
            if (state.selectedRoute && state.selectedRoute.geometry && state.selectedRoute.geometry.length > 1) {
                map.fitBounds(L.latLngBounds(state.selectedRoute.geometry), { padding: [40, 40] });
            } else {
                map.setView([-16.3989, -71.5369], 13);
            }
        });
    }

    // Inicializar por defecto en la pestaña "Rutas" mostrando la lista de consorcios C2..C11 sobre el mapa claro
    renderAgenciesAccordion();
})();
