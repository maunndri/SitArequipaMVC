/**
 * Visualizador interactivo de Rutas y Paraderos Georreferenciados del SIT Arequipa
 * con coordenadas reales extraídas de WikiRoutes (https://wikiroutes.info/es/arequipa).
 * Cumple con Content-Security-Policy (script-src 'self' sin unsafe-inline).
 */
document.addEventListener("DOMContentLoaded", function () {
    const svg = document.getElementById("mapaWikiRoutes");
    const items = Array.from(document.querySelectorAll(".paradero-wiki-item"));
    const detalleBox = document.getElementById("detalleParaderoSeleccionado");
    const filtroInput = document.getElementById("filtroParaderosWiki");
    const selectorRutaDash = document.getElementById("selectorRutaDashboard");

    if (selectorRutaDash) {
        selectorRutaDash.addEventListener("change", function () {
            const id = selectorRutaDash.value;
            if (id) {
                window.location.href = selectorRutaDash.getAttribute("data-base-url") + "?id=" + encodeURIComponent(id);
            }
        });
    }

    if (filtroInput) {
        filtroInput.addEventListener("input", function () {
            const q = filtroInput.value.trim().toLowerCase();
            items.forEach(function (el) {
                const texto = (el.getAttribute("data-nombre") || "").toLowerCase();
                el.style.display = (!q || texto.indexOf(q) !== -1) ? "" : "none";
            });
        });
    }

    if (!svg || items.length === 0) return;

    const colorRuta = svg.getAttribute("data-color") || "#0033b8";
    const codigoRuta = svg.getAttribute("data-codigo") || "BT 1";

    const puntos = items.map(function (el, idx) {
        return {
            idx: idx,
            orden: el.getAttribute("data-orden") || String(idx + 1),
            nombre: el.getAttribute("data-nombre") || ("Paradero " + (idx + 1)),
            lat: parseFloat(el.getAttribute("data-lat") || "-16.3988"),
            lon: parseFloat(el.getAttribute("data-lon") || "-71.5369"),
            url: el.getAttribute("data-url") || "https://wikiroutes.info/es/arequipa",
            elemento: el
        };
    });

    let minLat = Infinity, maxLat = -Infinity, minLon = Infinity, maxLon = -Infinity;
    puntos.forEach(function (p) {
        if (p.lat < minLat) minLat = p.lat;
        if (p.lat > maxLat) maxLat = p.lat;
        if (p.lon < minLon) minLon = p.lon;
        if (p.lon > maxLon) maxLon = p.lon;
    });

    const W = 760;
    const H = 360;
    const PAD_X = 56;
    const PAD_Y = 42;
    const spanLon = Math.max(0.005, maxLon - minLon);
    const spanLat = Math.max(0.005, maxLat - minLat);

    function proyectar(lat, lon) {
        const x = PAD_X + ((lon - minLon) / spanLon) * (W - 2 * PAD_X);
        const y = H - PAD_Y - ((lat - minLat) / spanLat) * (H - 2 * PAD_Y);
        return { x: Math.round(x * 10) / 10, y: Math.round(y * 10) / 10 };
    }

    const ns = "http://www.w3.org/2000/svg";
    while (svg.firstChild) svg.removeChild(svg.firstChild);

    // 1. Cuadrícula cartográfica de fondo (Arequipa WGS84)
    for (let gx = PAD_X; gx <= W - PAD_X; gx += 110) {
        const line = document.createElementNS(ns, "line");
        line.setAttribute("x1", String(gx));
        line.setAttribute("y1", "16");
        line.setAttribute("x2", String(gx));
        line.setAttribute("y2", String(H - 16));
        line.setAttribute("stroke", "#1e293b");
        line.setAttribute("stroke-width", "1");
        line.setAttribute("stroke-dasharray", "3,4");
        svg.appendChild(line);
    }
    for (let gy = PAD_Y; gy <= H - PAD_Y; gy += 70) {
        const line = document.createElementNS(ns, "line");
        line.setAttribute("x1", "16");
        line.setAttribute("y1", String(gy));
        line.setAttribute("x2", String(W - 16));
        line.setAttribute("y2", String(gy));
        line.setAttribute("stroke", "#1e293b");
        line.setAttribute("stroke-width", "1");
        line.setAttribute("stroke-dasharray", "3,4");
        svg.appendChild(line);
    }

    // 2. Polilínea del trazo geográfico de la ruta
    const coordsPoly = puntos.map(function (p) {
        const xy = proyectar(p.lat, p.lon);
        p.x = xy.x;
        p.y = xy.y;
        return xy.x + "," + xy.y;
    }).join(" ");

    const halo = document.createElementNS(ns, "polyline");
    halo.setAttribute("points", coordsPoly);
    halo.setAttribute("fill", "none");
    halo.setAttribute("stroke", colorRuta);
    halo.setAttribute("stroke-width", "9");
    halo.setAttribute("stroke-linecap", "round");
    halo.setAttribute("stroke-linejoin", "round");
    halo.setAttribute("stroke-opacity", "0.22");
    svg.appendChild(halo);

    const polyline = document.createElementNS(ns, "polyline");
    polyline.setAttribute("points", coordsPoly);
    polyline.setAttribute("fill", "none");
    polyline.setAttribute("stroke", colorRuta);
    polyline.setAttribute("stroke-width", "3.5");
    polyline.setAttribute("stroke-linecap", "round");
    polyline.setAttribute("stroke-linejoin", "round");
    svg.appendChild(polyline);

    // 3. Marcadores interactivos de paraderos
    const circulos = [];

    function seleccionarParadero(p) {
        circulos.forEach(function (c, i) {
            const esTerminal = (i === 0 || i === puntos.length - 1);
            c.setAttribute("r", i === p.idx ? "8" : (esTerminal ? "6" : "4.5"));
            c.setAttribute("fill", i === p.idx ? "#f36f00" : (esTerminal ? "#10b981" : "#ffffff"));
            c.setAttribute("stroke-width", i === p.idx ? "3" : "2");
        });
        items.forEach(function (el, i) {
            if (i === p.idx) {
                el.classList.add("activo");
            } else {
                el.classList.remove("activo");
            }
        });
        if (detalleBox) {
            detalleBox.textContent = "";
            const strong = document.createElement("strong");
            strong.textContent = "Paradero #" + p.orden + ": " + p.nombre;
            const coordsSpan = document.createElement("span");
            coordsSpan.textContent = " · Coordenadas GPS: " + p.lat.toFixed(6) + ", " + p.lon.toFixed(6) + " ";
            const link = document.createElement("a");
            link.href = p.url;
            link.target = "_blank";
            link.rel = "noopener";
            link.textContent = "↗ Comprobar punto en WikiRoutes";
            detalleBox.appendChild(strong);
            detalleBox.appendChild(coordsSpan);
            detalleBox.appendChild(link);
        }
    }

    const pasoEtiqueta = Math.max(1, Math.floor(puntos.length / 7));

    puntos.forEach(function (p, i) {
        const esTerminal = (i === 0 || i === puntos.length - 1);
        const circle = document.createElementNS(ns, "circle");
        circle.setAttribute("cx", String(p.x));
        circle.setAttribute("cy", String(p.y));
        circle.setAttribute("r", esTerminal ? "6" : "4.5");
        circle.setAttribute("fill", esTerminal ? "#10b981" : "#ffffff");
        circle.setAttribute("stroke", colorRuta);
        circle.setAttribute("stroke-width", "2");
        circle.style.cursor = "pointer";

        const title = document.createElementNS(ns, "title");
        title.textContent = "#" + p.orden + " " + p.nombre + " (" + p.lat.toFixed(5) + ", " + p.lon.toFixed(5) + ")";
        circle.appendChild(title);

        circle.addEventListener("click", function () {
            seleccionarParadero(p);
        });
        svg.appendChild(circle);
        circulos.push(circle);

        if (esTerminal || i % pasoEtiqueta === 0) {
            const label = document.createElementNS(ns, "text");
            const offsetY = (i % 2 === 0) ? -11 : 17;
            label.setAttribute("x", String(Math.min(W - 95, Math.max(14, p.x - 24))));
            label.setAttribute("y", String(Math.min(H - 10, Math.max(18, p.y + offsetY))));
            label.setAttribute("fill", esTerminal ? "#34d399" : "#e2e8f0");
            label.setAttribute("font-size", esTerminal ? "11" : "9.8");
            label.setAttribute("font-weight", esTerminal ? "700" : "500");
            label.textContent = (p.nombre.length > 24 ? p.nombre.substring(0, 22) + "…" : p.nombre);
            svg.appendChild(label);
        }

        p.elemento.addEventListener("click", function () {
            seleccionarParadero(p);
        });
    });

    // Etiqueta de referencia de ruta en la esquina superior izquierda del mapa
    const badgeText = document.createElementNS(ns, "text");
    badgeText.setAttribute("x", "18");
    badgeText.setAttribute("y", "24");
    badgeText.setAttribute("fill", "#94a3b8");
    badgeText.setAttribute("font-size", "11");
    badgeText.setAttribute("font-weight", "600");
    badgeText.textContent = "WikiRoutes Arequipa (-16.4092, -71.5374) · Ruta " + codigoRuta + " (" + puntos.length + " paraderos georreferenciados)";
    svg.appendChild(badgeText);

    seleccionarParadero(puntos[0]);
});
