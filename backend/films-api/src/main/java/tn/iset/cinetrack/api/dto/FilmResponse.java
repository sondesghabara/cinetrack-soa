package tn.iset.cinetrack.api.dto;

import java.time.LocalDateTime;
import tn.iset.cinetrack.api.model.Film;

public record FilmResponse(
        Long id,
        Integer tmdbId,
        String type,
        String titre,
        String synopsis,
        String posterPath,
        String backdropPath,
        Double noteTmdb,
        String annee,
        String statut,
        Integer note,
        String avis,
        LocalDateTime dateAjout) {

    public static FilmResponse from(Film f) {
        return new FilmResponse(f.getId(), f.getTmdbId(), f.getType(), f.getTitre(), f.getSynopsis(),
                f.getPosterPath(), f.getBackdropPath(), f.getNoteTmdb(), f.getAnnee(), f.getStatut(),
                f.getNote() == null ? 0 : f.getNote(), f.getAvis(), f.getDateAjout());
    }
}
