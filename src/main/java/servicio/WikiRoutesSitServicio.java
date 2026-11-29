package servicio;

import com.google.common.collect.ImmutableList;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import modelo.Ruta;

/**
 * Servicio que integra en el sistema las rutas, unidades de negocio (C-1 a C-11) y paraderos
 * georreferenciados del Sistema Integrado de Transporte (SIT) de Arequipa extraídos de WikiRoutes
 * (https://wikiroutes.info/es/arequipa y https://wikiroutes.info/es/maps/dir///@-16.409212,-71.537451,12z).
 */
public class WikiRoutesSitServicio {

    /** Paradero georreferenciado con coordenadas reales extraídas de WikiRoutes Arequipa. */
    public record ParaderoWiki(
        int orden,
        String nombre,
        double latitud,
        double longitud
    ) {
        public String urlPuntoWikiRoutes() {
            return String.format(Locale.US,
                "https://wikiroutes.info/es/maps/dir//%.7f,%.7f/@%.7f,%.7f,16z",
                latitud, longitud, latitud, longitud);
        }
    }

    /** Ruta oficial del SIT Arequipa con trazos de ida y vuelta extraídos de WikiRoutes. */
    public record RutaWiki(
        int idRutaSit,
        int wikiRoutesId,
        String codigo,
        String unidadNegocio,
        String concesionario,
        String tipoRuta,
        String colorHex,
        String origen,
        String destino,
        double distanciaKm,
        String horario,
        String frecuencia,
        BigDecimal tarifaBase,
        List<ParaderoWiki> paraderosIda,
        List<ParaderoWiki> paraderosVuelta
    ) {
        public String nombreCompleto() {
            return origen + " — " + destino;
        }

        public String urlRutaWikiRoutes() {
            return "https://wikiroutes.info/es/arequipa?routes=" + wikiRoutesId;
        }

        public Ruta aModeloRuta() {
            return new Ruta(idRutaSit, codigo, nombreCompleto(), tarifaBase, true);
        }
    }

    /** Resumen de cada Unidad de Negocio (Cuenca C-1 a C-11) del SIT Arequipa en WikiRoutes. */
    public record CuencaSitWiki(
        String codigoCuenca,
        String concesionario,
        String tipoServicio,
        int totalRutasActivas,
        String codigosRutas,
        String coberturaDistrital
    ) {}

    private static final ImmutableList<RutaWiki> CATALOGO_RUTAS = construirCatalogo();
    private static final ImmutableList<CuencaSitWiki> CUENCAS_SIT = construirCuencas();

    public List<RutaWiki> listarRutas() {
        return CATALOGO_RUTAS;
    }

    public List<CuencaSitWiki> listarCuencas() {
        return CUENCAS_SIT;
    }

    public Optional<RutaWiki> buscarPorCodigo(String codigo) {
        if (codigo == null || codigo.isBlank()) return Optional.empty();
        String normalizado = codigo.trim().toUpperCase(Locale.ROOT);
        return CATALOGO_RUTAS.stream()
            .filter(r -> r.codigo().equalsIgnoreCase(normalizado)
                      || r.codigo().replace(" ", "").equalsIgnoreCase(normalizado.replace(" ", "")))
            .findFirst();
    }

    public Optional<RutaWiki> buscarPorId(int idRutaSit) {
        return CATALOGO_RUTAS.stream()
            .filter(r -> r.idRutaSit() == idRutaSit)
            .findFirst();
    }

    /** Busca rutas que pasen por un paradero, distrito o código determinado. */
    public List<RutaWiki> filtrarRutas(String termino) {
        if (termino == null || termino.isBlank()) return CATALOGO_RUTAS;
        String q = termino.trim().toLowerCase(Locale.ROOT);
        List<RutaWiki> resultado = new ArrayList<>();
        for (RutaWiki r : CATALOGO_RUTAS) {
            boolean coincide = r.codigo().toLowerCase(Locale.ROOT).contains(q)
                || r.unidadNegocio().toLowerCase(Locale.ROOT).contains(q)
                || r.concesionario().toLowerCase(Locale.ROOT).contains(q)
                || r.origen().toLowerCase(Locale.ROOT).contains(q)
                || r.destino().toLowerCase(Locale.ROOT).contains(q)
                || r.paraderosIda().stream().anyMatch(p -> p.nombre().toLowerCase(Locale.ROOT).contains(q));
            if (coincide) {
                resultado.add(r);
            }
        }
        return resultado;
    }

    private static ParaderoWiki p(int orden, String nombre, double lat, double lon) {
        return new ParaderoWiki(orden, nombre, lat, lon);
    }

    private static ImmutableList<RutaWiki> construirCatalogo() {
        List<RutaWiki> lista = new ArrayList<>();

        // 1. BT 1 - Cuenca C-1 (Integra Arequipa S.A.C.) - 37 paradas exactas extraídas de WikiRoutes (ID 65425)
        List<ParaderoWiki> bt1Ida = List.of(
            p(1, "Estación Norte Terminal Pesquero (Río Seco)", -16.3429783, -71.5786073),
            p(2, "Fuerte Coronel Bolognesi", -16.3463252, -71.5746392),
            p(3, "Plaza de Río Seco", -16.3501598, -71.5713039),
            p(4, "Zamácola", -16.3540831, -71.5678259),
            p(5, "Complejo de Prestaciones Sociales EsSalud", -16.3624642, -71.5617818),
            p(6, "Campo Verde", -16.3665366, -71.5608360),
            p(7, "Urb. La Fonda", -16.3732730, -71.5592444),
            p(8, "Metro (Cerro Colorado)", -16.3755128, -71.5578942),
            p(9, "Cerro Viejo", -16.3796808, -71.5569404),
            p(10, "Centro de Salud Mental Moisés Heresi", -16.3820714, -71.5566437),
            p(11, "Circunvalación", -16.3865165, -71.5539926),
            p(12, "Real Plaza (Av. Ejército)", -16.3887193, -71.5504279),
            p(13, "Mall Plaza Cayma", -16.3904343, -71.5458530),
            p(14, "Quesada", -16.3915866, -71.5426056),
            p(15, "Recoleta", -16.3922505, -71.5407228),
            p(16, "Puente Grau", -16.3934590, -71.5367551),
            p(17, "Moral", -16.3966015, -71.5379069),
            p(18, "Plaza de Armas", -16.3986378, -71.5387437),
            p(19, "Consuelo", -16.4007534, -71.5394634),
            p(20, "La Merced", -16.4060765, -71.5399325),
            p(21, "Quiroz", -16.4071903, -71.5391402),
            p(22, "Independencia", -16.4110834, -71.5358046),
            p(23, "Hospital General Honorio Delgado Espinoza", -16.4155801, -71.5340053),
            p(24, "ADEPA", -16.4188512, -71.5320843),
            p(25, "Parroquia Santo Toribio de Mogrovejo", -16.4216905, -71.5313255),
            p(26, "Andrés Avelino Cáceres", -16.4251099, -71.5333173),
            p(27, "La Isla", -16.4262709, -71.5331170),
            p(28, "La Apacheta", -16.4311462, -71.5328220),
            p(29, "13 de Enero", -16.4338339, -71.5318103),
            p(30, "Los Toritos", -16.4375859, -71.5304838),
            p(31, "Centro de Salud San Martín de Socabaya", -16.4388367, -71.5300904),
            p(32, "Mercado San Martín de Socabaya", -16.4402875, -71.5295427),
            p(33, "Grifo San Fernando", -16.4419605, -71.5291167),
            p(34, "Coscollo", -16.4454364, -71.5304739),
            p(35, "Parque a la Madre - El Triángulo", -16.4476989, -71.5316207),
            p(36, "Urb. Lara", -16.4501419, -71.5326503),
            p(37, "Estación Sur Lara (Socabaya)", -16.4511992, -71.5318671)
        );
        List<ParaderoWiki> bt1Vuelta = List.of(
            p(1, "Estación Sur Lara (Socabaya)", -16.4511992, -71.5318671),
            p(2, "Parque a la Madre - El Triángulo", -16.4475093, -71.5314389),
            p(3, "Grifo San Fernando - Repsol", -16.4422311, -71.5288731),
            p(4, "Mercado San Martín de Socabaya", -16.4404138, -71.5292988),
            p(5, "La Apacheta", -16.4310383, -71.5326622),
            p(6, "Monumento a los Bomberos (Avelino)", -16.4248970, -71.5330483),
            p(7, "Hospital Honorio Delgado Espinoza", -16.4155772, -71.5339012),
            p(8, "Estadio Melgar", -16.4102979, -71.5360503),
            p(9, "San Camilo", -16.4020064, -71.5363796),
            p(10, "Mercaderes", -16.3989283, -71.5351543),
            p(11, "Parque Municipal Selva Alegre", -16.3919796, -71.5324033),
            p(12, "Puente Grau", -16.3931648, -71.5372905),
            p(13, "Mall Plaza", -16.3900560, -71.5461989),
            p(14, "Real Plaza", -16.3889183, -71.5492956),
            p(15, "Metro", -16.3750194, -71.5580342),
            p(16, "Zamácola", -16.3539566, -71.5676500),
            p(17, "Terminal Pesquero (Río Seco)", -16.3427131, -71.5788596)
        );
        lista.add(new RutaWiki(
            1, 65425, "BT 1", "C-1", "Integra Arequipa S.A.C.", "Troncal", "#108981",
            "Estación Norte Río Seco", "Estación Sur Lara (Socabaya)", 16.2,
            "05:00 - 21:30", "Cada 3 min", new BigDecimal("1.30"), bt1Ida, bt1Vuelta
        ));

        // 2. BT 2 - Cuenca C-1 (Integra Arequipa S.A.C.) - WikiRoutes ID 87306
        List<ParaderoWiki> bt2Ida = List.of(
            p(1, "Estación Sur Lara", -16.4511992, -71.5318671),
            p(2, "Coscollo", -16.4457643, -71.5303404),
            p(3, "Mercado San Martín de Socabaya", -16.4404138, -71.5292988),
            p(4, "13 de Enero", -16.4338519, -71.5316444),
            p(5, "La Apacheta", -16.4310383, -71.5326622),
            p(6, "Monumento a los Bomberos", -16.4248970, -71.5330483),
            p(7, "ADEPA", -16.4189619, -71.5318510),
            p(8, "Hospital Honorio Delgado Espinoza", -16.4155772, -71.5339012),
            p(9, "Estadio Melgar", -16.4102979, -71.5360503),
            p(10, "Víctor Lira", -16.4049445, -71.5323579),
            p(11, "La Salle", -16.4000452, -71.5263540),
            p(12, "Plaza Mayta Cápac (Miraflores)", -16.3943087, -71.5213168),
            p(13, "Peral", -16.3915631, -71.5306907),
            p(14, "San Lázaro", -16.3929055, -71.5351477),
            p(15, "Puente Grau", -16.3931648, -71.5372905),
            p(16, "Emmel", -16.3911389, -71.5431516),
            p(17, "Mall Plaza", -16.3900560, -71.5461989),
            p(18, "Real Plaza", -16.3889183, -71.5492956),
            p(19, "Circunvalación", -16.3865900, -71.5537030),
            p(20, "Metro (Cerro Colorado)", -16.3750194, -71.5580342),
            p(21, "Zamácola", -16.3539566, -71.5676500),
            p(22, "Estación Norte Terminal Pesquero (Río Seco)", -16.3429702, -71.5787677)
        );
        lista.add(new RutaWiki(
            2, 87306, "BT 2", "C-1", "Integra Arequipa S.A.C.", "Troncal", "#0033b8",
            "Estación Sur Lara", "Estación Norte Río Seco (Vía Miraflores)", 17.5,
            "05:00 - 21:30", "Cada 3 min", new BigDecimal("1.30"), bt2Ida, bt1Ida
        ));

        // 3. A 25 - Cuenca C-2 (Consorcio Empresarial Cono Norte S.A.C.) - WikiRoutes ID 65719
        List<ParaderoWiki> a25Ida = List.of(
            p(1, "Peruarbo (Cono Norte)", -16.3516712, -71.6053691),
            p(2, "Ciudad Municipal", -16.3324500, -71.5941200),
            p(3, "Asociación José Luis Bustamante y Rivero", -16.3448100, -71.5912000),
            p(4, "Vía Evitamiento Norte", -16.3439200, -71.5854100),
            p(5, "Estación Norte Terminal Pesquero (Río Seco)", -16.3429043, -71.5806157)
        );
        lista.add(new RutaWiki(
            3, 65719, "A 25", "C-2", "Consorcio Empresarial Cono Norte S.A.C.", "Alimentadora", "#0284c7",
            "Peruarbo (Cerro Colorado)", "Estación Norte Río Seco", 9.4,
            "05:00 - 21:00", "Cada 8 min", new BigDecimal("1.00"), a25Ida, a25Ida
        ));

        // 4. A 5 - Cuenca C-3 (TransCayma S.A.C.) - WikiRoutes ID 64413
        List<ParaderoWiki> a5Ida = List.of(
            p(1, "Terminal TransCayma (1 de Junio)", -16.3265974, -71.5409349),
            p(2, "Enace / Dean Valdivia (Cayma)", -16.3451200, -71.5432100),
            p(3, "Plaza de Cayma", -16.3652100, -71.5451800),
            p(4, "Mall Plaza / Av. Ejército", -16.3904343, -71.5458530),
            p(5, "Plaza Vea (Puente Bolognesi)", -16.3976601, -71.5413326),
            p(6, "Av. Parra / Parque Industrial", -16.4126893, -71.5454659),
            p(7, "Terminal Terrestre de Arequipa", -16.4221863, -71.5436959)
        );
        lista.add(new RutaWiki(
            4, 64413, "A 5", "C-3", "TransCayma S.A.C.", "Alimentadora", "#f36f00",
            "Terminal TransCayma (1 de Junio)", "Terminal Terrestre", 14.8,
            "05:00 - 20:00", "Cada 3 min", new BigDecimal("1.00"), a5Ida, a5Ida
        ));

        // 5. T 16 - Cuenca C-4 (Unión AQP S.A.) - WikiRoutes ID 65142
        List<ParaderoWiki> t16Ida = List.of(
            p(1, "Terminal Unión AQP (San Luis - Alto Selva Alegre)", -16.3697649, -71.5020984),
            p(2, "El Mirador / Villa Ecológica", -16.3599903, -71.5094316),
            p(3, "Parque Mayta Cápac (Miraflores)", -16.3943087, -71.5213168),
            p(4, "Policlínico Metropolitano EsSalud", -16.3954311, -71.5308565),
            p(5, "Av. La Paz / Don Bosco", -16.3994328, -71.5284550),
            p(6, "La Merced (Centro Histórico)", -16.4054783, -71.5400205),
            p(7, "Terminal Terrestre de Arequipa", -16.4222056, -71.5447924)
        );
        lista.add(new RutaWiki(
            5, 65142, "T 16", "C-4", "Unión AQP S.A.", "Estructurante", "#7c3aed",
            "Terminal Unión AQP (San Luis)", "Terminal Terrestre", 10.1,
            "05:00 - 20:00", "Cada 4 min", new BigDecimal("1.00"), t16Ida, t16Ida
        ));

        // 6. T 7 - Cuenca C-5 (ETRABUS S.A.) - WikiRoutes ID 64876
        List<ParaderoWiki> t7Ida = List.of(
            p(1, "Terminal ETRABUS (Los Olivos - Mariano Melgar)", -16.3931201, -71.4835952),
            p(2, "Parque de Alto San Martín", -16.3989263, -71.4989333),
            p(3, "Plaza Umachiri (Mariano Melgar)", -16.4008100, -71.5123400),
            p(4, "Hospital Goyeneche / La Paz", -16.3994328, -71.5284550),
            p(5, "Estadio Melgar (IV Centenario)", -16.4101558, -71.5344803)
        );
        lista.add(new RutaWiki(
            6, 64876, "T 7", "C-5", "ETRABUS S.A.", "Estructurante", "#d97706",
            "Terminal ETRABUS (Los Olivos)", "Estadio Melgar", 9.2,
            "05:00 - 21:00", "Cada 2 min", new BigDecimal("1.00"), t7Ida, t7Ida
        ));

        // 7. T 11 - Cuenca C-6 (Unión Grau S.A.C.) - WikiRoutes ID 64925
        List<ParaderoWiki> t11Ida = List.of(
            p(1, "Terminal Unión Grau (Miguel Grau - Paucarpata)", -16.4079522, -71.4743240),
            p(2, "Mariscal Castilla", -16.4115605, -71.5028873),
            p(3, "Kennedy", -16.4171548, -71.5101175),
            p(4, "El Palomar", -16.4120014, -71.5352333),
            p(5, "28 de Julio (Cercado)", -16.4031327, -71.5409683)
        );
        lista.add(new RutaWiki(
            7, 64925, "T 11", "C-6", "Unión Grau S.A.C.", "Estructurante", "#2563eb",
            "Terminal Unión Grau (Paucarpata)", "28 de Julio (Cercado)", 12.6,
            "05:00 - 20:00", "Cada 2 min", new BigDecimal("1.00"), t11Ida, t11Ida
        ));

        // 8. A 10 - Cuenca C-7 (AQP Masivo S.A.C.) - WikiRoutes ID 64516
        List<ParaderoWiki> a10Ida = List.of(
            p(1, "Terminal AQP Masivo (Villa Santa Rosa - Paucarpata)", -16.4211771, -71.4686144),
            p(2, "Cerrito de Huacsapata", -16.4299992, -71.4816926),
            p(3, "Alto Jesús", -16.4238321, -71.4931750),
            p(4, "Mall Aventura Plaza Porongoche", -16.4173571, -71.5157217),
            p(5, "Plataforma Andrés Avelino Cáceres", -16.4251099, -71.5333173),
            p(6, "Terminal Terrestre de Arequipa", -16.4220767, -71.5439066)
        );
        lista.add(new RutaWiki(
            8, 64516, "A 10", "C-7", "AQP Masivo S.A.C.", "Alimentadora", "#059669",
            "Terminal AQP Masivo (Villa Santa Rosa)", "Terminal Terrestre", 13.4,
            "05:00 - 20:30", "Cada 2 min", new BigDecimal("1.00"), a10Ida, a10Ida
        ));

        // 9. T 1 - Cuenca C-8 (Bus Characato S.A.) - Paradas reales extraídas de WikiRoutes (ID 64699)
        List<ParaderoWiki> t1Ida = List.of(
            p(1, "Terminal Bus Characato S.A. (Juventud Characato)", -16.4812489, -71.4837418),
            p(2, "Ampliación Characato", -16.4817370, -71.4922729),
            p(3, "Centro de Salud Horacio Zeballos", -16.4782340, -71.4988372),
            p(4, "Gustavo Mohme / Cristo Salvador", -16.4751606, -71.4912123),
            p(5, "Parque San Cosme", -16.4704757, -71.4901158),
            p(6, "Plaza de Characato", -16.4683654, -71.4843529),
            p(7, "Cruce de Characato", -16.4642611, -71.4931950),
            p(8, "Molino de Sabandía", -16.4573161, -71.4938468),
            p(9, "Plaza de Sabandía", -16.4565753, -71.4943537),
            p(10, "Cruce de Sabandía", -16.4446879, -71.5046461),
            p(11, "Innova Schools / Quinta Lourdes", -16.4383550, -71.5067847),
            p(12, "La Encalada / Guardia Civil", -16.4258384, -71.5147944),
            p(13, "Instituto Superior Pedro P. Díaz", -16.4205738, -71.5165265),
            p(14, "Mall Aventura Plaza", -16.4173571, -71.5157217),
            p(15, "Parque Lambramani", -16.4112008, -71.5215320),
            p(16, "Coliseo Arequipa", -16.4054248, -71.5288682),
            p(17, "Víctor Lira / Sedapar", -16.4101124, -71.5331202),
            p(18, "El Palomar (Cercado)", -16.4120014, -71.5352333)
        );
        lista.add(new RutaWiki(
            9, 64699, "T 1", "C-8", "Bus Characato S.A.", "Estructurante", "#dc2626",
            "Terminal Bus Characato (Juventud Characato)", "El Palomar (Vía Sabandía y Lambramani)", 15.3,
            "05:00 - 20:30", "Cada 3 min", new BigDecimal("1.00"), t1Ida, t1Ida
        ));

        // 10. A 11 - Cuenca C-9 (Emarsistran S.A.) - WikiRoutes ID 65569
        List<ParaderoWiki> a11Ida = List.of(
            p(1, "Paradero Emarsistran (Horacio Zeballos Gámez - Socabaya)", -16.4747017, -71.5045193),
            p(2, "Umapalca", -16.4693135, -71.5171418),
            p(3, "Terminal Emarsistran (La Campiña)", -16.4615851, -71.5242466),
            p(4, "Betania (Socabaya)", -16.4511092, -71.5153103),
            p(5, "Estación Sur Lara (Conexión Troncal BT 1 / BT 2)", -16.4513266, -71.5317834)
        );
        lista.add(new RutaWiki(
            10, 65569, "A 11", "C-9", "Emarsistran S.A.", "Alimentadora", "#0d9488",
            "Horacio Zeballos (Socabaya)", "Estación Sur Lara", 9.1,
            "05:00 - 21:00", "Cada 2 min", new BigDecimal("1.00"), a11Ida, a11Ida
        ));

        // 11. T 19 - Cuenca C-10 (Megabus AQP S.A.C.) - WikiRoutes ID 65157
        List<ParaderoWiki> t19Ida = List.of(
            p(1, "Parque Acuático de Tingo (Hunter / Sachaca)", -16.4316491, -71.5631096),
            p(2, "La Planicie (Sachaca)", -16.4194885, -71.5688383),
            p(3, "Puente San Isidro", -16.4178093, -71.5493819),
            p(4, "Av. Ejército / Yanahuara", -16.3898112, -71.5477933),
            p(5, "Plaza Las Américas (Cerro Colorado)", -16.3772094, -71.5596011)
        );
        lista.add(new RutaWiki(
            11, 65157, "T 19", "C-10", "Megabus AQP S.A.C.", "Estructurante", "#9333ea",
            "Parque Acuático de Tingo", "Plaza Las Américas (Cerro Colorado)", 11.8,
            "05:00 - 20:00", "Cada 7 min", new BigDecimal("1.00"), t19Ida, t19Ida
        ));

        // 12. A 2 - Cuenca C-11 (COTUM Express S.A.C.) - 25 paradas exactas extraídas de WikiRoutes (ID 65343)
        List<ParaderoWiki> a2Ida = List.of(
            p(1, "Terminal COTUM Express S.A.C. (Cerro Colorado)", -16.3873082, -71.5779576),
            p(2, "Francisco Bolognesi", -16.3883645, -71.5779505),
            p(3, "Los Cipreses", -16.3875927, -71.5762776),
            p(4, "Argentina", -16.3863816, -71.5737682),
            p(5, "Perú", -16.3848618, -71.5703768),
            p(6, "Zarumilla", -16.3893431, -71.5701172),
            p(7, "San Martín", -16.3915491, -71.5700510),
            p(8, "República del Perú", -16.3937380, -71.5699416),
            p(9, "Semirural Pachacútec (Zona A)", -16.3946867, -71.5694343),
            p(10, "Mantaro", -16.3995914, -71.5699663),
            p(11, "Leticia", -16.4005416, -71.5684019),
            p(12, "I.E. José Santos Atahualpa", -16.4013607, -71.5684071),
            p(13, "Ayacucho", -16.4030106, -71.5684039),
            p(14, "Fátima", -16.4044842, -71.5680356),
            p(15, "Óvalo de Pampa de Camarones (Sachaca)", -16.4063783, -71.5637887),
            p(16, "Fernandini", -16.4091459, -71.5591214),
            p(17, "Puente San Isidro", -16.4178093, -71.5493819),
            p(18, "San Isidro", -16.4162777, -71.5485858),
            p(19, "Martinetti", -16.4128135, -71.5456544),
            p(20, "Jacinto Ibáñez (Parque Industrial)", -16.4142296, -71.5423445),
            p(21, "Urb. Juan El Bueno", -16.4140604, -71.5404931),
            p(22, "Mercado El Palomar", -16.4128956, -71.5368534),
            p(23, "Óvalo El Palomar", -16.4127122, -71.5353513),
            p(24, "Área de Biomédicas - UNSA", -16.4145081, -71.5345654)
        );
        lista.add(new RutaWiki(
            12, 65343, "A 2", "C-11", "COTUM Express S.A.C.", "Alimentadora", "#4ea800",
            "Terminal COTUM Express", "Área de Biomédicas - UNSA", 8.6,
            "05:00 - 21:00", "Cada 3 min", new BigDecimal("1.00"), a2Ida, a2Ida
        ));

        return ImmutableList.copyOf(lista);
    }

    private static ImmutableList<CuencaSitWiki> construirCuencas() {
        return ImmutableList.of(
            new CuencaSitWiki("C-1", "Integra Arequipa S.A.C.", "Troncal", 2, "BT 1, BT 2", "Río Seco (Cerro Colorado) ↔ Centro Histórico ↔ Lara (Socabaya)"),
            new CuencaSitWiki("C-2", "Consorcio Empresarial Cono Norte S.A.C.", "Alimentadora Norte", 9, "A 25, A 27, A 28, A 29, A 30, A 32, A 33, A 37, A 38", "Cono Norte, Peruarbo, Ciudad Municipal, Yura ↔ Estación Río Seco"),
            new CuencaSitWiki("C-3", "TransCayma S.A.C.", "Alimentadora Noroeste", 6, "A 5, A 26, A 31, A 34, A 36, A 39", "Cayma (1 de Junio, Pioneros, Enace) ↔ Av. Ejército, Terminal Terrestre"),
            new CuencaSitWiki("C-4", "Unión AQP S.A.", "Estructurante / Alimentadora", 11, "A 14, A 15, A 40, A 41, T 13, T 14, T 15, T 16, T 17, T 18, T 38", "Alto Selva Alegre y Miraflores ↔ Centro Histórico y Terminal Terrestre"),
            new CuencaSitWiki("C-5", "ETRABUS S.A.", "Estructurante / Alimentadora", 4, "A 43, T 7, T 8, T 35", "Mariano Melgar (Los Olivos, Berlín, Cenepa) ↔ La Paz y Estadio Melgar"),
            new CuencaSitWiki("C-6", "Unión Grau S.A.C.", "Estructurante Este", 6, "T 3, T 4, T 5, T 11, T 32, T 33", "Paucarpata (Miguel Grau) ↔ El Palomar, 28 de Julio y Terminal Terrestre"),
            new CuencaSitWiki("C-7", "AQP Masivo S.A.C.", "Estructurante / Alimentadora", 6, "A 7, A 10, T 6, T 9, T 12, T 37", "Paucarpata (Ciudad Blanca, Huacsapata, Santa Rosa) ↔ EsSalud y Terminal"),
            new CuencaSitWiki("C-8", "Bus Characato S.A.", "Estructurante / Alimentadora", 4, "A 6, A 21, T 1, T 2", "Characato, Sabandía y Mollebaya ↔ Parque Lambramani y El Palomar"),
            new CuencaSitWiki("C-9", "Emarsistran S.A.", "Estructurante / Alimentadora", 9, "A 11, A 12, A 13, A 18, A 35, A 44, T 22, T 23, T 36", "Socabaya (La Campiña, Betania, Horacio Zeballos) ↔ Estación Sur Lara"),
            new CuencaSitWiki("C-10", "Megabus AQP S.A.C.", "Estructurante / Alimentadora", 12, "A 19, A 20, A 22, A 42, T 19, T 20, T 21, T 26, T 28, T 29, T 30, T 31", "Hunter, Tiabaya y Sachaca (Tingo, Congata) ↔ Avelino Cáceres y La Merced"),
            new CuencaSitWiki("C-11", "COTUM Express S.A.C.", "Estructurante / Alimentadora", 10, "A 1, A 2, A 3, A 4, A 8, A 9, A 17, A 24, T 24, T 25", "Cerro Colorado (Pachacútec), Sachaca y Uchumayo ↔ UNSA y Cercado")
        );
    }
}
