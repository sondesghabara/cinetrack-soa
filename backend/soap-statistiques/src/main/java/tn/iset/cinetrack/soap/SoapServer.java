package tn.iset.cinetrack.soap;

import com.sun.net.httpserver.HttpContext;
import com.sun.net.httpserver.HttpServer;
import jakarta.xml.ws.Endpoint;
import java.net.InetSocketAddress;
import java.util.concurrent.Executors;

/** Serveur JAX-WS simple : publie le service sur http://localhost:8081/ws/statistiques */
public class SoapServer {

    public static void main(String[] args) throws Exception {
        int port = Integer.parseInt(System.getenv().getOrDefault("SOAP_PORT", "8081"));
        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
        HttpContext context = server.createContext("/ws/statistiques");
        context.getFilters().add(new CorsFilter());

        Endpoint endpoint = Endpoint.create(new StatistiquesFilms());
        endpoint.publish(context);

        server.setExecutor(Executors.newFixedThreadPool(4));
        server.start();
        System.out.println("Service SOAP démarré.");
        System.out.println("WSDL : http://localhost:" + port + "/ws/statistiques?wsdl");
    }
}
