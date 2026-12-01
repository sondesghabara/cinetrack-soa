package tn.iset.cinetrack.api.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.net.URI;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import tn.iset.cinetrack.api.dto.FilmRequest;
import tn.iset.cinetrack.api.dto.FilmResponse;
import tn.iset.cinetrack.api.model.Film;
import tn.iset.cinetrack.api.repository.FilmRepository;
import tn.iset.cinetrack.api.security.AuthInterceptor;

@RestController
@RequestMapping("/api/films")
@SecurityRequirement(name = "bearerAuth")
@Tag(name = "Films", description = "Liste personnelle de films et séries (protégée par jeton)")
public class FilmController {

    private static final List<String> STATUTS = List.of("avoir", "encours", "vu");

    private final FilmRepository films;

    public FilmController(FilmRepository films) {
        this.films = films;
    }

    private long userId(HttpServletRequest request) {
        return (Long) request.getAttribute(AuthInterceptor.USER_ID);
    }

    private static void appliquer(Film f, FilmRequest b) {
        f.setTmdbId(b.tmdbId());
        f.setType(b.type());
        f.setTitre(b.titre());
        f.setSynopsis(b.synopsis());
        f.setPosterPath(b.posterPath());
        f.setBackdropPath(b.backdropPath());
        f.setNoteTmdb(b.noteTmdb());
        f.setAnnee(b.annee());
        f.setStatut(b.statut());
        f.setNote(b.note() == null ? 0 : b.note());
        f.setAvis(b.avis());
    }

    @Operation(summary = "Lister mes films", description = "Filtre optionnel ?statut=avoir|encours|vu")
    @GetMapping
    public List<FilmResponse> lister(@RequestParam(required = false) String statut, HttpServletRequest request) {
        long uid = userId(request);
        List<Film> resultat;
        if (statut == null || statut.isBlank()) {
            resultat = films.findByUserIdOrderByDateAjoutDesc(uid);
        } else {
            if (!STATUTS.contains(statut)) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Statut invalide (avoir, encours ou vu)");
            }
            resultat = films.findByUserIdAndStatutOrderByDateAjoutDesc(uid, statut);
        }
        return resultat.stream().map(FilmResponse::from).toList();
    }

    @Operation(summary = "Lire un film", description = "200 ou 404 si introuvable")
    @GetMapping("/{id}")
    public FilmResponse lire(@PathVariable Long id, HttpServletRequest request) {
        Film f = films.findByIdAndUserId(id, userId(request))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Film introuvable"));
        return FilmResponse.from(f);
    }

    @Operation(summary = "Ajouter un film", description = "201 + en-tête Location, 409 si déjà dans la liste")
    @PostMapping
    public ResponseEntity<FilmResponse> creer(@Valid @RequestBody FilmRequest body, HttpServletRequest request) {
        long uid = userId(request);
        if (films.existsByUserIdAndTmdbIdAndType(uid, body.tmdbId(), body.type())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ce titre est déjà dans votre liste");
        }
        Film f = new Film();
        f.setUserId(uid);
        appliquer(f, body);
        f.setDateAjout(LocalDateTime.now());
        films.save(f);
        return ResponseEntity.created(URI.create("/api/films/" + f.getId())).body(FilmResponse.from(f));
    }

    @Operation(summary = "Modifier un film", description = "Met à jour statut, note et avis. 200 ou 404")
    @PutMapping("/{id}")
    public FilmResponse modifier(@PathVariable Long id, @Valid @RequestBody FilmRequest body,
                                 HttpServletRequest request) {
        Film f = films.findByIdAndUserId(id, userId(request))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Film introuvable"));
        appliquer(f, body);
        films.save(f);
        return FilmResponse.from(f);
    }

    @Operation(summary = "Supprimer un film", description = "204 sans contenu, 404 si introuvable")
    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void supprimer(@PathVariable Long id, HttpServletRequest request) {
        Film f = films.findByIdAndUserId(id, userId(request))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Film introuvable"));
        films.delete(f);
    }
}
