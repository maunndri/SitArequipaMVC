package test;

import static org.junit.jupiter.api.Assertions.*;

import filtro.AutenticacionFilter;
import filtro.MdcMonitoreoFilter;
import java.lang.reflect.Proxy;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import modelo.EstadoTarjeta;
import modelo.PerfilTarifa;
import modelo.Rol;
import modelo.SesionUsuario;
import modelo.TarjetaDetalle;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.slf4j.MDC;
import seguridad.PermisosAcceso;
import servicio.MantenimientoServicio;
import servicio.MantenimientoServicio.EstadoScriptMantenimiento;
import servicio.MantenimientoServicio.ResultadoHeartbeat;
import servicio.MantenimientoServicio.ResultadoRespaldo;
import servicio.MonitoreoServicio;
import servicio.MonitoreoServicio.EventoAuditoriaMdc;
import servicio.MonitoreoServicio.MetricasJvm;
import servicio.MonitoreoServicio.SaludSistemaOperativo;
import servicio.WikiRoutesSitServicio;
import servicio.WikiRoutesSitServicio.CuencaSitWiki;
import servicio.WikiRoutesSitServicio.ParaderoWiki;
import servicio.WikiRoutesSitServicio.RutaWiki;
import util.IntegridadSha256Util;

/**
 * Suite de Pruebas Unitarias y de Integración para Mantenimiento y Monitoreo (Proyecto Final Integrador I):
 * 1. Mantenimiento: Scripts (.sh, .bat, .cron, .sql), respaldos 3-2-1, integridad SHA-256, limpieza /tmp y Heartbeat.
 * 2. Monitoreo: Bitácora estructurada con MDC (logs/auditoria.log), métricas JVM/APM, Prometheus y Salud del SO.
 * 3. Rúbrica Proyecto Final: Configuración Maven Shade (Uber-JAR) y control de acceso RBAC a /app/monitoreo.
 */
class MantenimientoMonitoreoTest {

    @TempDir
    Path tempDir;

    // =========================================================================
    // 1. PRUEBAS DE INTEGRIDAD CRIPTOGRÁFICA SHA-256 Y RESPALDOS (REGLA 3-2-1)
    // =========================================================================

    @Test
    @DisplayName("SHA-256: Calcula y verifica correctamente el código de integridad de archivos y paquetes")
    void sha256CalculaYVerificaIntegridad() throws Exception {
        Path archivo = tempDir.resolve("paquete_entrega_sit.zip");
        byte[] contenido = "SIT-AREQUIPA-MVC-PROYECTO-FINAL-2026".getBytes(StandardCharsets.UTF_8);
        Files.write(archivo, contenido);

        String hashBytes = IntegridadSha256Util.calcularSha256(contenido);
        String hashArchivo = IntegridadSha256Util.calcularSha256(archivo);

        assertEquals(64, hashArchivo.length(), "El hash SHA-256 hexadecimal debe tener 64 caracteres");
        assertEquals(hashBytes, hashArchivo);
        assertTrue(IntegridadSha256Util.verificarIntegridad(archivo, hashArchivo));
        assertFalse(IntegridadSha256Util.verificarIntegridad(archivo, "0000" + hashArchivo.substring(4)));

        String lineaChecksum = IntegridadSha256Util.generarLineaChecksum(archivo);
        assertTrue(lineaChecksum.endsWith("  paquete_entrega_sit.zip"));
    }

    @Test
    @DisplayName("Mantenimiento (Backup 3-2-1): Genera volcado SQL y archivo de verificación .sha256")
    void generaRespaldoSqlConArchivoSha256() throws Exception {
        MantenimientoServicio servicio = new MantenimientoServicio();
        List<TarjetaDetalle> padron = List.of(
            new TarjetaDetalle("SIT-100001", 1, "Carlos Quispe", "DNI", "70123456",
                "carlos@utp.edu.pe", "958123456", PerfilTarifa.GENERAL,
                EstadoTarjeta.ACTIVA, new BigDecimal("15.50"), LocalDate.now())
        );

        ResultadoRespaldo res = servicio.generarRespaldoSqlConSha256(tempDir, padron);
        assertNotNull(res);
        assertTrue(res.tamanoBytes() > 0);
        assertEquals(64, res.hashSha256().length());

        Path sqlPath = tempDir.resolve(res.nombreArchivo());
        Path shaPath = tempDir.resolve(res.nombreArchivo() + ".sha256");
        assertTrue(Files.isRegularFile(sqlPath), "Debe existir el archivo .sql generado");
        assertTrue(Files.isRegularFile(shaPath), "Debe existir el archivo .sha256 generado");
        assertTrue(IntegridadSha256Util.verificarIntegridad(sqlPath, res.hashSha256()));
    }

    @Test
    @DisplayName("Mantenimiento (Depuración /tmp): Elimina archivos temporales de Apache POI SXSSF y reportes")
    void depuraArchivosTemporalesEnDirectorioTmp() throws Exception {
        Path poiTemp = tempDir.resolve("poi-sxssf-sheet-12345.xlsx");
        Path repTemp = tempDir.resolve("sit_reporte_diario.pdf");
        Path archivoProtegido = tempDir.resolve("configuracion_sistema.properties");

        Files.writeString(poiTemp, "datos-temporales-poi");
        Files.writeString(repTemp, "datos-temporales-pdf");
        Files.writeString(archivoProtegido, "activo=true");

        MantenimientoServicio servicio = new MantenimientoServicio();
        int eliminados = servicio.depurarArchivosTemporales(tempDir, 0);

        assertEquals(2, eliminados, "Debe eliminar únicamente los 2 archivos temporales");
        assertFalse(Files.exists(poiTemp));
        assertFalse(Files.exists(repTemp));
        assertTrue(Files.exists(archivoProtegido), "No debe eliminar archivos que no sean temporales");
    }

    @Test
    @DisplayName("Mantenimiento (Heartbeat y Scripts): Verifica conectividad y presencia de scripts .sh/.bat/.cron/.sql")
    void auditaScriptsMantenimientoYHeartbeat() {
        MantenimientoServicio servicio = new MantenimientoServicio();
        ResultadoHeartbeat hb = servicio.verificarHeartbeat(true, 25);
        assertTrue(hb.operativo());
        assertTrue(hb.latenciaMs() >= 1);
        assertTrue(hb.detalle().contains("PostgreSQL JDBC"));

        List<EstadoScriptMantenimiento> scripts = servicio.auditarScriptsMantenimiento(Path.of("."));
        assertEquals(8, scripts.size(), "Debe auditar los 8 scripts del plan de mantenimiento");
        for (EstadoScriptMantenimiento sc : scripts) {
            assertTrue(sc.presente(), "Debe existir el script en el repositorio: " + sc.nombre());
            assertEquals(64, sc.sha256().length(), "Cada script debe contar con su hash SHA-256: " + sc.nombre());
        }
    }

    // =========================================================================
    // 2. PRUEBAS DE MONITOREO, MDC, JVM APM Y SALUD DEL SISTEMA OPERATIVO
    // =========================================================================

    @Test
    @DisplayName("Monitoreo (JVM APM): Obtiene métricas en tiempo real de Heap, Hilos activos y Garbage Collector")
    void obtieneMetricasDesempenoJvm() {
        MonitoreoServicio monitoreo = new MonitoreoServicio();
        MetricasJvm jvm = monitoreo.obtenerMetricasJvm();

        assertNotNull(jvm);
        assertTrue(jvm.heapUsadoMB() >= 0);
        assertTrue(jvm.heapMaximoMB() >= jvm.heapUsadoMB());
        assertTrue(jvm.porcentajeUsoHeap() >= 0 && jvm.porcentajeUsoHeap() <= 100);
        assertTrue(jvm.hilosActivos() >= 1);
        assertTrue(jvm.parametrosRecomendadosJvm().contains("-Xms512m -Xmx2048m"));
    }

    @Test
    @DisplayName("Monitoreo (OS Health): Supervisa CPU, memoria RAM física y espacio en disco I/O")
    void obtieneMetricasSaludSistemaOperativo() {
        MonitoreoServicio monitoreo = new MonitoreoServicio();
        SaludSistemaOperativo so = monitoreo.obtenerSaludSo();

        assertNotNull(so);
        assertNotNull(so.nombreSo());
        assertTrue(so.nucleosCpu() >= 1);
        assertTrue(so.cargaCpuSistemaPorcentaje() >= 0.0);
        assertTrue(so.ramTotalMB() > 0);
        assertTrue(so.discoTotalGB() > 0);
    }

    @Test
    @DisplayName("Monitoreo (MDC & Bitácora): Registra eventos con txId, usuario e IP sanitizando CRLF")
    void registraEventosConContextoMdcYZeroLeak() {
        MonitoreoServicio monitoreo = new MonitoreoServicio();
        MDC.put("txId", "TX-TEST0001");
        MDC.put("usuario", "admin");
        MDC.put("rol", "ADMINISTRADOR");
        MDC.put("ip", "192.168.1.50");

        try {
            monitoreo.registrarEventoAuditoria(
                "INFO",
                "RECARGA_SALDO\r\n[FAKE_LOG]",
                "Tarjeta SIT-****-0001 recargada con S/ 20.00"
            );
        } finally {
            MDC.clear();
        }

        List<EventoAuditoriaMdc> eventos = monitoreo.listarEventosRecientes();
        assertFalse(eventos.isEmpty());
        EventoAuditoriaMdc ultimo = eventos.get(0);
        assertEquals("TX-TEST0001", ultimo.txId());
        assertEquals("admin", ultimo.usuario());
        assertEquals("192.168.1.50", ultimo.ip());
        assertFalse(ultimo.accion().contains("\r"));
        assertFalse(ultimo.accion().contains("\n"));
    }

    @Test
    @DisplayName("Monitoreo (MdcMonitoreoFilter): Inyecta cabecera X-Transaction-Id y limpia MDC al finalizar")
    void filtroMdcInyectaContextoYLimpiaAlTerminar() throws Exception {
        MdcMonitoreoFilter filtro = new MdcMonitoreoFilter();
        Map<String, String> headers = new HashMap<>();
        Map<String, Object> attrs = new HashMap<>();
        attrs.put(AutenticacionFilter.ATRIBUTO_SESION,
            new SesionUsuario(1, 1, "admin", Rol.ADMINISTRADOR, 9999999999L));

        HttpServletRequest req = (HttpServletRequest) Proxy.newProxyInstance(
            HttpServletRequest.class.getClassLoader(),
            new Class<?>[]{HttpServletRequest.class},
            (p, m, a) -> switch (m.getName()) {
                case "getRemoteAddr" -> "10.0.0.15";
                case "getAttribute" -> attrs.get((String) a[0]);
                default -> null;
            }
        );
        HttpServletResponse resp = (HttpServletResponse) Proxy.newProxyInstance(
            HttpServletResponse.class.getClassLoader(),
            new Class<?>[]{HttpServletResponse.class},
            (p, m, a) -> switch (m.getName()) {
                case "setHeader" -> { headers.put((String) a[0], (String) a[1]); yield null; }
                case "getStatus" -> 200;
                default -> null;
            }
        );

        String[] mdcDentroDePeticion = new String[2];
        filtro.doFilter(req, resp, (rq, rs) -> {
            mdcDentroDePeticion[0] = MDC.get("txId");
            mdcDentroDePeticion[1] = MDC.get("usuario");
        });

        assertNotNull(mdcDentroDePeticion[0]);
        assertTrue(mdcDentroDePeticion[0].startsWith("TX-"));
        assertEquals("admin", mdcDentroDePeticion[1]);
        assertEquals(mdcDentroDePeticion[0], headers.get(MdcMonitoreoFilter.HEADER_TX_ID));
        assertNull(MDC.get("txId"), "MDC debe limpiarse en el bloque finally para evitar fugas entre hilos");
    }

    @Test
    @DisplayName("Monitoreo (Prometheus APM): Exporta métricas de JVM, SO y peticiones HTTP en formato Prometheus")
    void exportaMetricasFormatoPrometheus() {
        MonitoreoServicio monitoreo = new MonitoreoServicio();
        monitoreo.registrarPeticionHttp(200, 35);
        monitoreo.registrarPeticionHttp(500, 120);

        String prom = monitoreo.exportarMetricasPrometheus();
        assertTrue(prom.contains("sit_jvm_heap_used_megabytes"));
        assertTrue(prom.contains("sit_jvm_threads_active"));
        assertTrue(prom.contains("sit_os_cpu_load_percent"));
        assertTrue(prom.contains("sit_http_requests_total 2"));
        assertTrue(prom.contains("sit_http_errors_total 1"));
    }

    @Test
    @DisplayName("Rúbrica Proyecto Final: pom.xml configura maven-shade-plugin (Uber-jar) y RBAC protege /app/monitoreo")
    void verificaMavenShadePluginYPermisosMonitoreo() throws Exception {
        PermisosAcceso permisos = new PermisosAcceso();
        assertTrue(permisos.permitido("/app/monitoreo", Rol.ADMINISTRADOR));
        assertTrue(permisos.permitido("/app/monitoreo", Rol.PERSONAL_CONTROL));
        assertFalse(permisos.permitido("/app/monitoreo", Rol.OPERADOR_PV),
            "El operador de punto de venta no debe acceder al panel de infraestructura/monitoreo");

        Path pomPath = Files.isRegularFile(Path.of("pom.xml"))
            ? Path.of("pom.xml")
            : Path.of("SitArequipaMVC/pom.xml");
        String pomXml = Files.readString(pomPath, StandardCharsets.UTF_8);
        assertTrue(pomXml.contains("maven-shade-plugin"),
            "pom.xml debe incluir maven-shade-plugin para empaquetado Uber-jar");
    }

    // =========================================================================
    // 3. PRUEBAS DE INTEGRACIÓN CARTOGRÁFICA WIKIROUTES SIT AREQUIPA (/app/rutas)
    // =========================================================================

    @Test
    @DisplayName("WikiRoutes SIT Arequipa: Carga las 11 Cuencas (C-1 a C-11) y rutas troncales/alimentadoras con coordenadas GPS")
    void wikiRoutesSitArequipaCargaRutasYParaderosGeorreferenciados() {
        WikiRoutesSitServicio wiki = new WikiRoutesSitServicio();
        List<CuencaSitWiki> cuencas = wiki.listarCuencas();
        assertEquals(11, cuencas.size(), "Debe registrar las 11 Unidades de Negocio (C-1 a C-11) del SIT Arequipa");

        int totalRutasCatalogo = cuencas.stream().mapToInt(CuencaSitWiki::totalRutasActivas).sum();
        assertEquals(79, totalRutasCatalogo, "Las 11 cuencas suman las 79 rutas urbanas activas en WikiRoutes Arequipa");

        RutaWiki bt1 = wiki.buscarPorCodigo("BT 1").orElseThrow();
        assertEquals(65425, bt1.wikiRoutesId());
        assertEquals("C-1", bt1.unidadNegocio());
        assertEquals(37, bt1.paraderosIda().size(), "La ruta Troncal BT 1 (Río Seco - Lara) cuenta con 37 paradas en WikiRoutes");

        ParaderoWiki primerParadero = bt1.paraderosIda().get(0);
        assertTrue(primerParadero.nombre().contains("Río Seco"));
        assertTrue(primerParadero.latitud() < -16.30 && primerParadero.latitud() > -16.55);
        assertTrue(primerParadero.longitud() < -71.45 && primerParadero.longitud() > -71.65);
        assertTrue(primerParadero.urlPuntoWikiRoutes().startsWith("https://wikiroutes.info/es/maps/dir//"));
        assertEquals("https://wikiroutes.info/es/arequipa?routes=65425", bt1.urlRutaWikiRoutes());
    }

    @Test
    @DisplayName("WikiRoutes SIT Arequipa: Filtrado por paradero o distrito y acceso RBAC a /app/rutas")
    void wikiRoutesFiltraPorParaderoYValidaPermisos() {
        WikiRoutesSitServicio wiki = new WikiRoutesSitServicio();
        List<RutaWiki> rutasUnsa = wiki.filtrarRutas("UNSA");
        assertFalse(rutasUnsa.isEmpty(), "Debe encontrar la ruta alimentadora A 2 hacia Biomédicas - UNSA");
        assertTrue(rutasUnsa.stream().anyMatch(r -> "A 2".equals(r.codigo())));

        List<RutaWiki> rutasSabandia = wiki.filtrarRutas("Sabandía");
        assertTrue(rutasSabandia.stream().anyMatch(r -> "T 1".equals(r.codigo())));

        PermisosAcceso permisos = new PermisosAcceso();
        assertTrue(permisos.permitido("/app/rutas", Rol.ADMINISTRADOR));
        assertTrue(permisos.permitido("/app/rutas", Rol.OPERADOR_PV));
        assertTrue(permisos.permitido("/app/rutas", Rol.PERSONAL_CONTROL));
    }
}
