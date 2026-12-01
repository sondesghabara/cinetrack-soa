package tn.iset.cinetrack.api.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record FilmRequest(
        @NotNull Integer tmdbId,
        @NotBlank @Pattern(regexp = "movie|tv", message = "doit valoir movie ou tv") String type,
        @NotBlank String titre,
        @Size(max = 2000) String synopsis,
        String posterPath,
        String backdropPath,
        Double noteTmdb,
        String annee,
        @NotBlank @Pattern(regexp = "avoir|encours|vu", message = "doit valoir avoir, encours ou vu") String statut,
        @Min(0) @Max(5) Integer note,
        @Size(max = 2000) String avis) {
}
