package controlador;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import servicio.WikiRoutesSitServicio.ParaderoWiki;
import servicio.WikiRoutesSitServicio.RutaWiki;

/**
 * Controlador Web del Módulo de Rutas y Paraderos del SIT Arequipa (/app/rutas),
 * alimentado con la cartografía, unidades de negocio (C-1 a C-11) y coordenadas
 * reales extraídas de WikiRoutes Arequipa (https://wikiroutes.info/es/arequipa).
 */
@WebServlet(name = "RutasServlet", urlPatterns = {"/app/rutas"})
public class RutasServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        Contenedor c = contenedor();
        String termino = req.getParameter("q");
        String idParam = req.getParameter("id");
        String codigoParam = req.getParameter("codigo");
        String sentido = "vuelta".equalsIgnoreCase(req.getParameter("sentido")) ? "vuelta" : "ida";

        List<RutaWiki> rutasFiltradas = c.wikiRoutes.filtrarRutas(termino);
        if (rutasFiltradas.isEmpty()) {
            rutasFiltradas = c.wikiRoutes.listarRutas();
        }

        RutaWiki seleccionada = rutasFiltradas.get(0);
        if (idParam != null && !idParam.isBlank()) {
            try {
                int idBuscado = Integer.parseInt(idParam.trim());
                seleccionada = c.wikiRoutes.buscarPorId(idBuscado).orElse(seleccionada);
            } catch (NumberFormatException ignored) {}
        } else if (codigoParam != null && !codigoParam.isBlank()) {
            seleccionada = c.wikiRoutes.buscarPorCodigo(codigoParam).orElse(seleccionada);
        }

        List<ParaderoWiki> paraderosActivos = "vuelta".equals(sentido)
            ? seleccionada.paraderosVuelta()
            : seleccionada.paraderosIda();

        req.setAttribute("nombreUsuario", sesion(req).username());
        req.setAttribute("rolUsuario", sesion(req).rol().name());
        req.setAttribute("terminoBusqueda", termino != null ? termino : "");
        req.setAttribute("sentidoActual", sentido);
        req.setAttribute("rutasWiki", rutasFiltradas);
        req.setAttribute("todasLasRutas", c.wikiRoutes.listarRutas());
        req.setAttribute("rutaSeleccionada", seleccionada);
        req.setAttribute("paraderosActivos", paraderosActivos);
        req.setAttribute("cuencasWiki", c.wikiRoutes.listarCuencas());
        mostrar(req, resp, "rutas.jsp");
    }
}
