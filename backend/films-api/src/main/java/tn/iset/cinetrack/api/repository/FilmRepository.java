package tn.iset.cinetrack.api.repository;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import tn.iset.cinetrack.api.model.Film;

public interface FilmRepository extends JpaRepository<Film, Long> {
    List<Film> findByUserIdOrderByDateAjoutDesc(Long userId);
    List<Film> findByUserIdAndStatutOrderByDateAjoutDesc(Long userId, String statut);
    Optional<Film> findByIdAndUserId(Long id, Long userId);
    boolean existsByUserIdAndTmdbIdAndType(Long userId, Integer tmdbId, String type);
}
