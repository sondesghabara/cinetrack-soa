package tn.iset.cinetrack.soap;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;

/** Client de l'API REST : le service SOAP réutilise les données du service REST (composition de services). */
public class FilmsApiClient {

    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();
    private final ObjectMapper mapper = new ObjectMapper();
    private final String baseUrl = System.getenv().getOrDefault("API_BASE_URL", "http://localhost:8080");
    private final String serviceKey = System.getenv().getOrDefault("SERVICE_KEY", "cinetrack-service-key");

    public List<FilmResume> films(long idUtilisateur) {
        try {
            HttpRequest request = HttpRequest
                    .newBuilder(URI.create(baseUrl + "/api/internal/utilisateurs/" + idUtilisateur + "/films"))
                    .timeout(Duration.ofSeconds(10))
                    .header("X-Service-Key", serviceKey)
                    .GET()
                    .build();
            HttpResponse<String> response = http.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) {
                throw new IllegalStateException("L'API REST a répondu " + response.statusCode());
            }
            List<FilmResume> resultat = new ArrayList<>();
            for (JsonNode n : mapper.readTree(response.body())) {
                resultat.add(new FilmResume(n.path("statut").asText(), n.path("note").asInt(0)));
            }
            return resultat;
        } catch (IOException e) {
            throw new IllegalStateException("API REST injoignable : " + e.getMessage(), e);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("Appel interrompu", e);
        }
    }
}
