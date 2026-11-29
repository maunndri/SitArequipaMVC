package util;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;

/**
 * Utilidad criptográfica para Verificación de Integridad SHA-256 de respaldos (.sql, .tar.gz, .zip)
 * y artefactos ejecutables (.war, -uber.jar), cumpliendo las pautas de Mantenimiento del Proyecto Final.
 */
public final class IntegridadSha256Util {

    private IntegridadSha256Util() {}

    /** Calcula el hash SHA-256 en hexadecimal (64 caracteres en minúscula) de un arreglo de bytes. */
    public static String calcularSha256(byte[] datos) {
        if (datos == null) {
            throw new IllegalArgumentException("Los datos para calcular SHA-256 no pueden ser nulos");
        }
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest(datos);
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("Algoritmo SHA-256 no disponible en la JVM", e);
        }
    }

    /** Calcula el hash SHA-256 en streaming (buffer de 8 KB) de un archivo físico en disco. */
    public static String calcularSha256(Path archivo) throws IOException {
        if (archivo == null || !Files.isRegularFile(archivo)) {
            throw new IllegalArgumentException("El archivo especificado no existe o no es válido: " + archivo);
        }
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] buffer = new byte[8192];
            try (InputStream in = Files.newInputStream(archivo)) {
                int leidos;
                while ((leidos = in.read(buffer)) != -1) {
                    md.update(buffer, 0, leidos);
                }
            }
            return HexFormat.of().formatHex(md.digest());
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("Algoritmo SHA-256 no disponible en la JVM", e);
        }
    }

    /** Genera una línea con formato estándar GNU coreutils sha256sum: "<hash>  <nombre_archivo>". */
    public static String generarLineaChecksum(Path archivo) throws IOException {
        String hash = calcularSha256(archivo);
        return hash + "  " + archivo.getFileName().toString();
    }

    /** Verifica en tiempo constante si el archivo coincide con el código SHA-256 esperado. */
    public static boolean verificarIntegridad(Path archivo, String hashEsperadoHex) throws IOException {
        if (hashEsperadoHex == null || hashEsperadoHex.isBlank()) return false;
        String actual = calcularSha256(archivo);
        byte[] bActual = actual.toLowerCase().getBytes(StandardCharsets.UTF_8);
        byte[] bEsperado = hashEsperadoHex.trim().toLowerCase().getBytes(StandardCharsets.UTF_8);
        return MessageDigest.isEqual(bActual, bEsperado);
    }
}
