package tn.iset.cinetrack.api.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import tn.iset.cinetrack.api.dto.FilmResume;
import tn.iset.cinetrack.api.repository.FilmRepository;

/** Endpoint réservé au service SOAP (appel de service à service, clé X-Service-Key). */
@RestController
@RequestMapping("/api/internal")
@Tag(name = "Interne", description = "Utilisé uniquement par le service SOAP StatistiquesFilms")
public class InternalController {

    private final FilmRepository films;
    private final String serviceKey;

    public InternalController(FilmRepository films, @Value("${app.service.key}") String serviceKey) {
        this.films = films;
        this.serviceKey = serviceKey;
    }

    @Operation(summary = "Résumé (statut, note) des films d'un utilisateur")
    @GetMapping("/utilisateurs/{id}/films")
    public List<FilmResume> resume(@PathVariable Long id,
                                   @RequestHeader(value = "X-Service-Key", required = false) String key) {
        if (!serviceKey.equals(key)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Clé de service invalide");
        }
        return films.findByUserIdOrderByDateAjoutDesc(id).stream()
                .map(f -> new FilmResume(f.getStatut(), f.getNote() == null ? 0 : f.getNote()))
                .toList();
    }
}
