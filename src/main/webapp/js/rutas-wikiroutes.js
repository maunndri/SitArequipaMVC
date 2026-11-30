/**
 * Visualizador de Rutas de Transporte Público de Arequipa (Diseño fiel a WikiRoutes Arequipa)
 * - Utiliza mosaicos oficiales de OpenStreetMap (https://tile.openstreetmap.org) que NO requieren API Key.
 * - Aplica el tema nocturno de calles de WikiRoutes (azul marino oscuro con vías ámbar/doradas) sólo a los tiles.
 * - Traza el recorrido siguiendo las calles reales de Arequipa (vía OSRM + paradas reales de WikiRoutes)
 *   con borde blanco exterior, línea azul interior y círculos blancos en cada parada.
 */
document.addEventListener("DOMContentLoaded", function () {
    const catalogo = window.WIKIROUTES_AREQUIPA || [];
    const mapContainer = document.getElementById("wikiMapCanvas");
    if (!mapContainer || typeof L === "undefined" || catalogo.length === 0) {
        return;
    }

    // 1. Inicializar mapa centrado en Arequipa (-16.4040, -71.5374) con OpenStreetMap (Libre de API Key)
    const map = L.map("wikiMapCanvas", {
        center: [-16.4040, -71.5374],
        zoom: 13,
        zoomControl: false,
        attributionControl: true
    });

    mapContainer.classList.add("wiki-dark-tiles");

    L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
        maxZoom: 19,
        attribution: "&copy; OpenStreetMap contributors"
    }).addTo(map);

    // Control de escala inferior derecha igual a WikiRoutes ("820 m")
    L.control.scale({ position: "bottomright", imperial: false, maxWidth: 110 }).addTo(map);

    const layerGroupRuta = L.layerGroup().addTo(map);
    const cacheGeometriaCalles = new Map();

    // Estado de la interfaz
    const initialCode = mapContainer.getAttribute("data-initial-code") || "A 1";
    let rutaActual = catalogo.find(function (r) { return r.code === initialCode; }) || catalogo[0];
    let dirIndex = 0;
    let mostrarInactivas = false;
    let tabActual = "urbano";
    let requestToken = 0;

    // Referencias DOM
    const gridAutobuses = document.getElementById("wikiBusGrid");
    const inputFiltro = document.getElementById("wikiCatalogFilter");
    const chkInactivas = document.getElementById("wikiShowInactive");
    const selectDireccion = document.getElementById("wikiDirectionSelect");
    const tituloRutaH1 = document.getElementById("wikiRouteMainTitle");
    const breadcrumbCurrent = document.getElementById("wikiBreadcrumbCurrent");
    const bannerInactiva = document.getElementById("wikiInactiveBanner");
    const cardHeaderH2 = document.getElementById("wikiCardDirectionTitle");
    const listaParadasEl = document.getElementById("wikiStopsListContainer");
    const metaHorarioEl = document.getElementById("wikiMetaSchedule");
    const metaTarifaBox = document.getElementById("wikiMetaFareBox");
    const metaTarifaEl = document.getElementById("wikiMetaFare");
    const metaInfoList = document.getElementById("wikiMetaInfoList");
    const seccionDetalleRuta = document.getElementById("wikiRouteDetailSection");

    // Botones flotantes del mapa
    const btnFullscreen = document.getElementById("wikiCtrlFullscreen");
    const btnZoomIn = document.getElementById("wikiCtrlZoomIn");
    const btnZoomOut = document.getElementById("wikiCtrlZoomOut");
    const btnLayer = document.getElementById("wikiCtrlLayer");
    const btnFit = document.getElementById("wikiCtrlFit");

    if (btnZoomIn) btnZoomIn.addEventListener("click", function () { map.zoomIn(); });
    if (btnZoomOut) btnZoomOut.addEventListener("click", function () { map.zoomOut(); });
    if (btnLayer) {
        btnLayer.addEventListener("click", function () {
            mapContainer.classList.toggle("wiki-dark-tiles");
        });
    }
    if (btnFit) {
        btnFit.addEventListener("click", function () {
            dibujarRecorridoEnMapa(true);
        });
    }
    if (btnFullscreen) {
        btnFullscreen.addEventListener("click", function () {
            const wrapper = document.getElementById("wikiMapWrapper") || mapContainer;
            if (!document.fullscreenElement && wrapper.requestFullscreen) {
                wrapper.requestFullscreen();
            } else if (document.exitFullscreen) {
                document.exitFullscreen();
            }
        });
    }

    if (chkInactivas) {
        chkInactivas.addEventListener("change", function () {
            mostrarInactivas = chkInactivas.checked;
            renderizarListaAutobuses();
        });
    }

    if (inputFiltro) {
        inputFiltro.addEventListener("input", function () {
            renderizarListaAutobuses();
        });
    }

    document.querySelectorAll(".wiki-tab-btn").forEach(function (btn) {
        btn.addEventListener("click", function () {
            document.querySelectorAll(".wiki-tab-btn").forEach(function (b) { b.classList.remove("activo"); });
            btn.classList.add("activo");
            tabActual = btn.getAttribute("data-tab") || "urbano";
            renderizarListaAutobuses();
        });
    });

    if (selectDireccion) {
        selectDireccion.addEventListener("change", function () {
            dirIndex = parseInt(selectDireccion.value || "0", 10) || 0;
            actualizarFichaRuta(true);
        });
    }

    function calcularKmRecorrido(dirObj) {
        if (dirObj && dirObj.km) return dirObj.km;
        const stops = (dirObj && dirObj.stops) ? dirObj.stops : [];
        if (stops.length < 2) return 8.8;
        let total = 0;
        for (let i = 0; i < stops.length - 1; i++) {
            const dLat = (stops[i + 1].lat - stops[i].lat) * 111.32;
            const dLon = (stops[i + 1].lon - stops[i].lon) * 106.8;
            total += Math.sqrt(dLat * dLat + dLon * dLon) * 1.25;
        }
        return Math.max(2.5, Math.round(total * 10) / 10);
    }

    // 2. Renderizar la cuadrícula de Autobuses igual a WikiRoutes Arequipa (step_12.png)
    function renderizarListaAutobuses() {
        if (!gridAutobuses) return;
        const q = (inputFiltro ? inputFiltro.value : "").trim().toLowerCase();
        while (gridAutobuses.firstChild) gridAutobuses.removeChild(gridAutobuses.firstChild);

        catalogo.forEach(function (r) {
            if (r.inactive && !mostrarInactivas) return;
            if (tabActual === "urbano" && r.suburbano) return;
            if (tabActual === "suburbano" && !r.suburbano) return;

            if (q) {
                const matchCode = r.code.toLowerCase().indexOf(q) !== -1;
                const matchAgencia = (r.agencia || "").toLowerCase().indexOf(q) !== -1;
                const matchCuenca = (r.cuenca || "").toLowerCase().indexOf(q) !== -1;
                const matchStop = (r.dirs || []).some(function (d) {
                    return (d.h2 || "").toLowerCase().indexOf(q) !== -1 ||
                        (d.stops || []).some(function (s) { return (s.n || "").toLowerCase().indexOf(q) !== -1; });
                });
                if (!matchCode && !matchAgencia && !matchCuenca && !matchStop) return;
            }

            const btn = document.createElement("button");
            btn.type = "button";
            const activa = (rutaActual && rutaActual.code === r.code);
            btn.className = "wiki-bus-pill" + (activa ? " seleccionada" : "");

            const badgeColor = document.createElement("span");
            badgeColor.className = "wiki-bus-color";
            badgeColor.style.backgroundColor = r.inactive ? "#52525b" : (r.color || "#2f5f5d");

            const textSpan = document.createElement("span");
            textSpan.className = "wiki-bus-code";
            textSpan.textContent = r.code;

            btn.appendChild(badgeColor);
            btn.appendChild(textSpan);

            btn.addEventListener("click", function () {
                rutaActual = r;
                dirIndex = 0;
                renderizarListaAutobuses();
                actualizarFichaRuta(true);
                if (seccionDetalleRuta) {
                    seccionDetalleRuta.scrollIntoView({ behavior: "smooth", block: "start" });
                }
            });

            gridAutobuses.appendChild(btn);
        });
    }

    // 3. Obtener el trazo por las calles reales de Arequipa usando OSRM (con caché en memoria)
    function obtenerTrazoPorCalles(keyCache, stops, callback) {
        if (cacheGeometriaCalles.has(keyCache)) {
            callback(cacheGeometriaCalles.get(keyCache));
            return;
        }
        // Si ya tiene muchas paradas consecutivas (como BT 1, BT 2, T 1, A 2) o menos de 2 paradas
        if (!stops || stops.length < 2) {
            callback([]);
            return;
        }
        // Tomar hasta 22 puntos de control para solicitar a OSRM el trazo exacto sobre las calles de Arequipa
        let waypoints = stops;
        if (stops.length > 22) {
            waypoints = [];
            const paso = (stops.length - 1) / 21;
            for (let i = 0; i < 21; i++) {
                waypoints.push(stops[Math.round(i * paso)]);
            }
            waypoints.push(stops[stops.length - 1]);
        }

        const coordsStr = waypoints.map(function (s) {
            return s.lon.toFixed(6) + "," + s.lat.toFixed(6);
        }).join(";");

        const urlOsrm = "https://router.project-osrm.org/route/v1/driving/" + coordsStr + "?overview=full&geometries=geojson";

        fetch(urlOsrm)
            .then(function (res) { return res.ok ? res.json() : null; })
            .then(function (data) {
                if (data && data.routes && data.routes[0] && data.routes[0].geometry && data.routes[0].geometry.coordinates) {
                    const latlngs = data.routes[0].geometry.coordinates.map(function (c) {
                        return [c[1], c[0]];
                    });
                    cacheGeometriaCalles.set(keyCache, latlngs);
                    callback(latlngs);
                }
            })
            .catch(function () {
                // Si no hay conexión externa, mantiene el trazo directo entre paradas
            });
    }

    // 4. Dibujar el recorrido en el mapa de Arequipa igual a step_14.png
    function dibujarRecorridoEnMapa(ajustarVista) {
        layerGroupRuta.clearLayers();
        if (!rutaActual || !rutaActual.dirs || rutaActual.dirs.length === 0) return;

        const dirObj = rutaActual.dirs[dirIndex] || rutaActual.dirs[0];
        const stops = dirObj.stops || [];
        if (stops.length === 0) return;

        const tokenActual = ++requestToken;
        const stopLatLngs = stops.map(function (s) { return [s.lat, s.lon]; });

        // Dibujo inmediato del trazo base + marcadores circulares blancos
        const haloBlanco = L.polyline(stopLatLngs, {
            color: "#ffffff",
            weight: 9,
            opacity: 0.95,
            lineCap: "round",
            lineJoin: "round"
        }).addTo(layerGroupRuta);

        const lineaAzul = L.polyline(stopLatLngs, {
            color: "#1e3a8a",
            weight: 5,
            opacity: 1.0,
            lineCap: "round",
            lineJoin: "round"
        }).addTo(layerGroupRuta);

        stops.forEach(function (s, idx) {
            const marker = L.circleMarker([s.lat, s.lon], {
                radius: (idx === 0 || idx === stops.length - 1) ? 6.5 : 5,
                fillColor: "#ffffff",
                color: "#1e40af",
                weight: 2.2,
                opacity: 1,
                fillOpacity: 1
            });

            const urlDir = "https://wikiroutes.info/es/maps/dir//" +
                s.lat.toFixed(7) + "," + s.lon.toFixed(7) + "/@" +
                s.lat.toFixed(7) + "," + s.lon.toFixed(7) + ",16z";

            const popupBox = document.createElement("div");
            popupBox.style.fontFamily = "'Segoe UI', sans-serif";
            popupBox.style.minWidth = "190px";

            const t1 = document.createElement("div");
            t1.style.fontWeight = "700";
            t1.style.fontSize = "13.5px";
            t1.style.color = "#0f172a";
            t1.textContent = s.n;

            const t2 = document.createElement("div");
            t2.style.fontSize = "12px";
            t2.style.color = "#475569";
            t2.style.margin = "3px 0 7px 0";
            t2.textContent = "Autobús " + rutaActual.code + " · Parada #" + (idx + 1);

            const aDir = document.createElement("a");
            aDir.href = urlDir;
            aDir.target = "_blank";
            aDir.rel = "noopener";
            aDir.style.fontSize = "12px";
            aDir.style.color = "#ea580c";
            aDir.style.fontWeight = "700";
            aDir.textContent = "↱ Direcciones hacia aquí";

            popupBox.appendChild(t1);
            popupBox.appendChild(t2);
            popupBox.appendChild(aDir);

            marker.bindPopup(popupBox);
            marker.bindTooltip(s.n, { direction: "top", offset: [0, -6] });
            marker.addTo(layerGroupRuta);
        });

        if (ajustarVista) {
            const bounds = L.latLngBounds(stopLatLngs);
            map.fitBounds(bounds, { padding: [42, 42], maxZoom: 15 });
        }

        // Ajustar la polilínea exactamente a las calles de Arequipa vía OSRM
        const keyCache = rutaActual.code + "_" + dirIndex;
        obtenerTrazoPorCalles(keyCache, stops, function (streetLatLngs) {
            if (tokenActual !== requestToken || !streetLatLngs || streetLatLngs.length < 2) return;
            haloBlanco.setLatLngs(streetLatLngs);
            lineaAzul.setLatLngs(streetLatLngs);
        });
    }

    // 5. Actualizar encabezados, selector de dirección del mapa y tarjeta de paradas e información
    function actualizarFichaRuta(ajustarVista) {
        if (!rutaActual) return;

        if (tituloRutaH1) {
            tituloRutaH1.textContent = "Ruta de autobús " + rutaActual.code + " en el mapa de Arequipa";
        }
        if (breadcrumbCurrent) {
            breadcrumbCurrent.textContent = rutaActual.code + " autobús";
        }
        if (bannerInactiva) {
            bannerInactiva.style.display = rutaActual.inactive ? "block" : "none";
        }

        // Poblar el selector flotante en la esquina superior izquierda del mapa
        if (selectDireccion) {
            while (selectDireccion.firstChild) selectDireccion.removeChild(selectDireccion.firstChild);
            (rutaActual.dirs || []).forEach(function (d, idx) {
                const km = calcularKmRecorrido(d);
                const opt = document.createElement("option");
                opt.value = String(idx);
                opt.textContent = d.h2.replace(" — ", " – ") + " (" + km + " km)";
                if (idx === dirIndex) opt.selected = true;
                selectDireccion.appendChild(opt);
            });
        }

        const dirObj = (rutaActual.dirs && rutaActual.dirs[dirIndex])
            ? rutaActual.dirs[dirIndex]
            : (rutaActual.dirs ? rutaActual.dirs[0] : null);

        if (dirObj) {
            if (cardHeaderH2) {
                cardHeaderH2.textContent = dirObj.h2;
            }
            if (metaHorarioEl) {
                metaHorarioEl.textContent = dirObj.sched || "05:00 - 21:00 cada 4 min";
            }
            if (metaTarifaBox && metaTarifaEl) {
                if (rutaActual.tarifa) {
                    metaTarifaBox.style.display = "block";
                    metaTarifaEl.textContent = "Tarifa: " + rutaActual.tarifa;
                } else {
                    metaTarifaBox.style.display = "none";
                }
            }

            if (metaInfoList) {
                while (metaInfoList.firstChild) metaInfoList.removeChild(metaInfoList.firstChild);
                const itemsInfo = [];
                if (rutaActual.cuenca) {
                    itemsInfo.push("* Unidad de Negocio: " + rutaActual.cuenca + " (Sistema Integrado de Transporte).");
                }
                const desc = rutaActual.descripcion ? (" (" + rutaActual.descripcion + ")") : "";
                itemsInfo.push("* Ruta " + (rutaActual.tipo || "Urbana") + ": " + rutaActual.code + desc + ".");
                if (rutaActual.agencia) {
                    itemsInfo.push("* Empresa Operadora: " + rutaActual.agencia + ".");
                }
                itemsInfo.push("* Autorización: SITransporte - Municipalidad Provincial de Arequipa (MPA).");

                itemsInfo.forEach(function (linea) {
                    const div = document.createElement("div");
                    div.textContent = linea;
                    metaInfoList.appendChild(div);
                });
            }

            if (listaParadasEl) {
                while (listaParadasEl.firstChild) listaParadasEl.removeChild(listaParadasEl.firstChild);
                (dirObj.stops || []).forEach(function (s) {
                    const row = document.createElement("div");
                    row.className = "wiki-stop-row";

                    const btnStop = document.createElement("button");
                    btnStop.type = "button";
                    btnStop.className = "wiki-stop-name-btn";
                    btnStop.textContent = s.n;
                    btnStop.addEventListener("click", function () {
                        map.flyTo([s.lat, s.lon], 16, { duration: 0.5 });
                    });

                    const urlDir = "https://wikiroutes.info/es/maps/dir//" +
                        s.lat.toFixed(7) + "," + s.lon.toFixed(7) + "/@" +
                        s.lat.toFixed(7) + "," + s.lon.toFixed(7) + ",16z";

                    const iconLink = document.createElement("a");
                    iconLink.href = urlDir;
                    iconLink.target = "_blank";
                    iconLink.rel = "noopener";
                    iconLink.className = "wiki-stop-dir-icon";
                    iconLink.title = "Direcciones hacia " + s.n;
                    iconLink.textContent = "↱";

                    row.appendChild(btnStop);
                    row.appendChild(iconLink);
                    listaParadasEl.appendChild(row);
                });
            }
        }

        dibujarRecorridoEnMapa(ajustarVista);
    }

    renderizarListaAutobuses();
    actualizarFichaRuta(true);
});
