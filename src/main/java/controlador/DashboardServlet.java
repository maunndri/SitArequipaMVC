package controlador;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "DashboardServlet", urlPatterns = {"/app/dashboard"})
public class DashboardServlet extends BaseServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Contenedor c = contenedor();
        req.setAttribute("nombreUsuario", sesion(req).username());
        req.setAttribute("rolUsuario", sesion(req).rol().name());
        req.setAttribute("rutasWiki", c.wikiRoutes.listarRutas());
        req.setAttribute("cuencasWiki", c.wikiRoutes.listarCuencas());
        req.setAttribute("rutaDestacada", c.wikiRoutes.buscarPorId(1).orElse(c.wikiRoutes.listarRutas().get(0)));
        req.setAttribute("totalTarjetasActivas", c.listarTarjetasConPasajeros().size());
        mostrar(req, resp, "dashboard.jsp");
    }
}
