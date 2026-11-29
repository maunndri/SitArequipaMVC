package filtro;

import controlador.Contenedor;
import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import modelo.SesionUsuario;
import org.slf4j.MDC;
import servicio.MonitoreoServicio;
import util.LogSeguroUtil;

/**
 * Filtro HTTP de Observabilidad y Trazabilidad con Contexto (Mapped Diagnostic Context - MDC).
 * Inyecta usuario autenticado, rol, dirección IP y un ID de transacción única (txId) en SLF4J/Logback,
 * mide la latencia HTTP y contabiliza la tasa de errores en MonitoreoServicio.
 */
public class MdcMonitoreoFilter implements Filter {

    public static final String HEADER_TX_ID = "X-Transaction-Id";
    private Contenedor contenedor;

    public MdcMonitoreoFilter() {}

    public MdcMonitoreoFilter(Contenedor contenedor) {
        this.contenedor = contenedor;
    }

    @Override
    public void init(FilterConfig config) {
        if (config != null && config.getServletContext() != null) {
            this.contenedor = (Contenedor) config.getServletContext().getAttribute("contenedor");
        }
    }

    @Override
    public void doFilter(ServletRequest rq, ServletResponse rs, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) rq;
        HttpServletResponse resp = (HttpServletResponse) rs;

        long inicioNs = System.nanoTime();
        String txId = MonitoreoServicio.generarTxId();
        String ip = LogSeguroUtil.sanitizarCRLF(req.getRemoteAddr() != null ? req.getRemoteAddr() : "127.0.0.1");

        SesionUsuario sesion = (SesionUsuario) req.getAttribute(AutenticacionFilter.ATRIBUTO_SESION);
        String usuario = sesion != null ? LogSeguroUtil.sanitizarCRLF(sesion.username()) : "ANONIMO";
        String rol = sesion != null ? sesion.rol().name() : "PUBLICO";

        MDC.put("txId", txId);
        MDC.put("usuario", usuario);
        MDC.put("rol", rol);
        MDC.put("ip", ip);
        resp.setHeader(HEADER_TX_ID, txId);

        try {
            chain.doFilter(rq, rs);
        } finally {
            long duracionMs = Math.max(0L, (System.nanoTime() - inicioNs) / 1_000_000L);
            if (contenedor != null && contenedor.monitoreo != null) {
                contenedor.monitoreo.registrarPeticionHttp(resp.getStatus(), duracionMs);
            }
            MDC.clear();
        }
    }

    @Override
    public void destroy() {}
}
