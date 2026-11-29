package controlador;

import java.io.IOException;
import java.nio.file.Path;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import modelo.TarjetaDetalle;
import servicio.MantenimientoServicio.ResultadoHeartbeat;
import servicio.MantenimientoServicio.ResultadoRespaldo;

/**
 * Controlador Web del Módulo de Monitoreo, Observabilidad y Mantenimiento Preventivo (/app/monitoreo).
 * Integra en el Centro de Control SIT:
 * - Métricas de desempeño JVM/APM (VisualVM / JConsole / Prometheus) y configuración Heap (-Xms512m -Xmx2048m).
 * - Salud del Sistema Operativo (OS Health: CPU, RAM física, I/O de Disco, Red/Sockets y Heartbeat BD).
 * - Bitácora estructurada de auditoría con Mapped Diagnostic Context (MDC: txId, usuario, rol, IP).
 * - Ejecución de tareas de mantenimiento preventivo (respaldos 3-2-1 con hash SHA-256 y limpieza de temporales).
 */
@WebServlet(name = "MonitoreoMantenimientoServlet", urlPatterns = {"/app/monitoreo"})
public class MonitoreoMantenimientoServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        Contenedor c = contenedor();

        // Endpoint APM para exportación de métricas en formato Prometheus / Micrometer
        if ("prometheus".equalsIgnoreCase(req.getParameter("formato"))) {
            resp.setContentType("text/plain; version=0.0.4; charset=UTF-8");
            resp.getWriter().write(c.monitoreo.exportarMetricasPrometheus());
            return;
        }

        // Endpoint Heartbeat invocado por Cron Job cada 15 minutos
        if ("heartbeat".equalsIgnoreCase(req.getParameter("accion"))) {
            List<TarjetaDetalle> tarjetas = c.listarTarjetasConPasajeros();
            ResultadoHeartbeat hb = c.mantenimiento.verificarHeartbeat(c.isBaseDatosActiva(), tarjetas.size());
            c.monitoreo.registrarEventoAuditoria("INFO", "HEARTBEAT_CHECK", hb.detalle());
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(
                "{\"operativo\":" + hb.operativo()
                + ",\"latenciaMs\":" + hb.latenciaMs()
                + ",\"timestamp\":\"" + hb.timestamp() + "\"}"
            );
            return;
        }

        cargarAtributosVista(req, c);
        mostrar(req, resp, "monitoreo.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        Contenedor c = contenedor();
        String tarea = req.getParameter("tarea");

        try {
            if ("respaldo".equals(tarea)) {
                Path dirBackups = Path.of(System.getProperty("java.io.tmpdir", "/tmp"), "sit-backups-321");
                ResultadoRespaldo res = c.mantenimiento.generarRespaldoSqlConSha256(
                    dirBackups, c.listarTarjetasConPasajeros()
                );
                c.monitoreo.registrarEventoAuditoria(
                    "INFO", "BACKUP_321_GENERADO",
                    "Archivo=" + res.nombreArchivo() + " | SHA-256=" + res.hashSha256()
                );
                req.setAttribute("mensajeExito",
                    "Respaldo generado (" + res.nombreArchivo() + "). Código SHA-256: " + res.hashSha256());
                req.setAttribute("ultimoRespaldo", res);
            } else if ("limpiar_tmp".equals(tarea)) {
                Path dirTmp = Path.of(System.getProperty("java.io.tmpdir", "/tmp"));
                int eliminados = c.mantenimiento.depurarArchivosTemporales(dirTmp, 0);
                c.monitoreo.registrarEventoAuditoria(
                    "INFO", "DEPURACION_TEMPORALES",
                    "Archivos temporales eliminados en /tmp: " + eliminados
                );
                req.setAttribute("mensajeExito",
                    "Mantenimiento preventivo ejecutado: " + eliminados + " archivos temporales depurados.");
            } else if ("heartbeat".equals(tarea)) {
                ResultadoHeartbeat hb = c.mantenimiento.verificarHeartbeat(
                    c.isBaseDatosActiva(), c.listarTarjetasConPasajeros().size()
                );
                c.monitoreo.registrarEventoAuditoria("INFO", "HEARTBEAT_MANUAL", hb.detalle());
                req.setAttribute("mensajeExito",
                    "Heartbeat OK (" + hb.latenciaMs() + " ms) - " + hb.detalle());
            }
        } catch (Exception e) {
            c.monitoreo.registrarEventoAuditoria("ERROR", "FALLA_MANTENIMIENTO", e.getMessage());
            req.setAttribute("error", "No se pudo completar la tarea de mantenimiento solicitada.");
        }

        cargarAtributosVista(req, c);
        mostrar(req, resp, "monitoreo.jsp");
    }

    private void cargarAtributosVista(HttpServletRequest req, Contenedor c) {
        List<TarjetaDetalle> tarjetas = c.listarTarjetasConPasajeros();
        req.setAttribute("nombreUsuario", sesion(req).username());
        req.setAttribute("rolUsuario", sesion(req).rol().name());
        req.setAttribute("metricasJvm", c.monitoreo.obtenerMetricasJvm());
        req.setAttribute("saludSo", c.monitoreo.obtenerSaludSo());
        req.setAttribute("totalPeticiones", c.monitoreo.getTotalPeticionesHttp());
        req.setAttribute("totalErrores", c.monitoreo.getTotalErroresHttp());
        req.setAttribute("latenciaPromedioMs", c.monitoreo.getLatenciaPromedioMs());
        req.setAttribute("tasaErroresPct", c.monitoreo.getTasaErroresPorcentaje());
        req.setAttribute("heartbeat", c.mantenimiento.verificarHeartbeat(c.isBaseDatosActiva(), tarjetas.size()));
        req.setAttribute("scriptsMantenimiento", c.mantenimiento.auditarScriptsMantenimiento(Path.of(".")));
        req.setAttribute("eventosAuditoria", c.monitoreo.listarEventosRecientes());
    }
}
