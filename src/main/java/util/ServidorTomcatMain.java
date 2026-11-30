package util;

import java.io.File;
import org.apache.catalina.WebResourceRoot;
import org.apache.catalina.core.StandardContext;
import org.apache.catalina.startup.Tomcat;
import org.apache.catalina.webresources.DirResourceSet;
import org.apache.catalina.webresources.StandardRoot;

/**
 * Lanzador embebido de Apache Tomcat 9 para mantener el backend de SIT Arequipa MVC
 * encendido permanentemente en http://localhost:8080 sin depender de la consola de Cargo.
 */
public class ServidorTomcatMain {

    public static void main(String[] args) throws Exception {
        int port = 8080;
        String portEnv = System.getenv("SIT_PORT");
        if (portEnv != null && !portEnv.isBlank()) {
            try {
                port = Integer.parseInt(portEnv.trim());
            } catch (NumberFormatException ignored) {}
        }

        File projectDir = new File(".").getCanonicalFile();
        if (!new File(projectDir, "src/main/webapp").exists() && new File(projectDir, "SitArequipaMVC/src/main/webapp").exists()) {
            projectDir = new File(projectDir, "SitArequipaMVC").getCanonicalFile();
        }

        File webappDir = new File(projectDir, "src/main/webapp").getCanonicalFile();
        File classesDir = new File(projectDir, "target/classes").getCanonicalFile();
        File baseDir = new File(projectDir, "target/tomcat-embedded").getCanonicalFile();
        baseDir.mkdirs();

        Tomcat tomcat = new Tomcat();
        tomcat.setBaseDir(baseDir.getAbsolutePath());
        tomcat.setPort(port);
        tomcat.getConnector(); // Inicializa el conector HTTP NIO en el puerto 8080

        StandardContext ctx = (StandardContext) tomcat.addWebapp("", webappDir.getAbsolutePath());
        ctx.setParentClassLoader(ServidorTomcatMain.class.getClassLoader());

        WebResourceRoot resources = new StandardRoot(ctx);
        if (classesDir.exists()) {
            resources.addPreResources(new DirResourceSet(
                resources, "/WEB-INF/classes", classesDir.getAbsolutePath(), "/"
            ));
        }
        ctx.setResources(resources);

        tomcat.start();
        System.out.println("=================================================================");
        System.out.println(" [OK] Servidor SIT Arequipa MVC ACTIVO en http://localhost:" + port);
        System.out.println("=================================================================");
        tomcat.getServer().await();
    }
}
