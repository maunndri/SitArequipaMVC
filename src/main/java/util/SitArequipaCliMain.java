package util;

import java.nio.file.Path;
import java.util.List;
import org.slf4j.MDC;
import servicio.MantenimientoServicio;
import servicio.MantenimientoServicio.EstadoScriptMantenimiento;
import servicio.MonitoreoServicio;
import servicio.MonitoreoServicio.MetricasJvm;
import servicio.MonitoreoServicio.SaludSistemaOperativo;

/**
 * Punto de entrada CLI del Uber-JAR generado por maven-shade-plugin (rúbrica del Proyecto Final).
 * Permite ejecutar diagnósticos de salud (JVM/OS Health), tareas de mantenimiento por Cron Job
 * y cálculo/verificación de firmas de integridad SHA-256 desde línea de comandos.
 */
public final class SitArequipaCliMain {

    private SitArequipaCliMain() {}

    public static void main(String[] args) throws Exception {
        MDC.put("txId", MonitoreoServicio.generarTxId());
        MDC.put("usuario", "CLI_CRON");
        MDC.put("rol", "ADMINISTRADOR");
        MDC.put("ip", "127.0.0.1");

        try {
            MonitoreoServicio monitoreo = new MonitoreoServicio();
            MantenimientoServicio mantenimiento = new MantenimientoServicio();

            if (args != null && args.length >= 2 && "--sha256".equals(args[0])) {
                Path archivo = Path.of(args[1]);
                System.out.println(IntegridadSha256Util.generarLineaChecksum(archivo));
                return;
            }

            if (args != null && args.length >= 1 && "--consolidar-diario".equals(args[0])) {
                int depurados = mantenimiento.depurarArchivosTemporales(
                    Path.of(System.getProperty("java.io.tmpdir", "/tmp")), 60
                );
                monitoreo.registrarEventoAuditoria(
                    "INFO", "CRON_CONSOLIDACION_DIARIA",
                    "Resumen diario ejecutado. Archivos temporales depurados: " + depurados
                );
                System.out.println("[OK] Consolidación nocturna y limpieza ejecutadas. Temporales eliminados: " + depurados);
                return;
            }

            MetricasJvm jvm = monitoreo.obtenerMetricasJvm();
            SaludSistemaOperativo so = monitoreo.obtenerSaludSo();
            List<EstadoScriptMantenimiento> scripts = mantenimiento.auditarScriptsMantenimiento(Path.of("."));

            System.out.println("======================================================================");
            System.out.println(" SIT AREQUIPA MVC - DIAGNOSTICO DE MONITOREO Y MANTENIMIENTO (UBER-JAR)");
            System.out.println("======================================================================");
            System.out.printf("JVM Heap       : %d MB / %d MB (%d%%) | Recomendado: %s%n",
                jvm.heapUsadoMB(), jvm.heapMaximoMB(), jvm.porcentajeUsoHeap(), jvm.parametrosRecomendadosJvm());
            System.out.printf("JVM Hilos & GC : %d hilos activos (pico %d) | GC: %d ciclos (%d ms)%n",
                jvm.hilosActivos(), jvm.hilosPico(), jvm.recoleccionesGc(), jvm.tiempoPausaGcMs());
            System.out.printf("Salud SO       : %s (%s) | CPU: %.1f%% (%d núcleos) | RAM libre: %d MB / %d MB%n",
                so.nombreSo(), so.arquitectura(), so.cargaCpuSistemaPorcentaje(),
                so.nucleosCpu(), so.ramLibreMB(), so.ramTotalMB());
            System.out.printf("Disco I/O      : %d GB usados / %d GB totales (%d%% libre: %d GB)%n",
                so.discoUsadoGB(), so.discoTotalGB(), so.porcentajeUsoDisco(), so.discoLibreGB());
            System.out.println("----------------------------------------------------------------------");
            System.out.println("Scripts de Mantenimiento Verificados (SHA-256):");
            for (EstadoScriptMantenimiento sc : scripts) {
                System.out.printf(" - %-32s [%s] SHA-256: %s%n",
                    sc.nombre(), sc.presente() ? "OK" : "FALTA", sc.sha256());
            }
            System.out.println("======================================================================");
        } finally {
            MDC.clear();
        }
    }
}
