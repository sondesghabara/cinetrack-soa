package tn.iset.cinetrack.api.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import java.time.LocalDateTime;

/** Film ou série enregistré dans la liste d'un utilisateur. */
@Entity
@Table(name = "films",
        uniqueConstraints = @UniqueConstraint(columnNames = {"user_id", "tmdb_id", "media_type"}))
public class Film {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "user_id", nullable = false)
    private Long userId;

    @Column(name = "tmdb_id", nullable = false)
    private Integer tmdbId;

    @Column(name = "media_type", nullable = false, length = 10)
    private String type;

    @Column(nullable = false)
    private String titre;

    @Column(length = 2000)
    private String synopsis;

    private String posterPath;
    private String backdropPath;
    private Double noteTmdb;
    private String annee;

    @Column(nullable = false, length = 10)
    private String statut;

    private Integer note;

    @Column(length = 2000)
    private String avis;

    private LocalDateTime dateAjout;

    public Long getId() { return id; }
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    public Integer getTmdbId() { return tmdbId; }
    public void setTmdbId(Integer tmdbId) { this.tmdbId = tmdbId; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }
    public String getSynopsis() { return synopsis; }
    public void setSynopsis(String synopsis) { this.synopsis = synopsis; }
    public String getPosterPath() { return posterPath; }
    public void setPosterPath(String posterPath) { this.posterPath = posterPath; }
    public String getBackdropPath() { return backdropPath; }
    public void setBackdropPath(String backdropPath) { this.backdropPath = backdropPath; }
    public Double getNoteTmdb() { return noteTmdb; }
    public void setNoteTmdb(Double noteTmdb) { this.noteTmdb = noteTmdb; }
    public String getAnnee() { return annee; }
    public void setAnnee(String annee) { this.annee = annee; }
    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }
    public Integer getNote() { return note; }
    public void setNote(Integer note) { this.note = note; }
    public String getAvis() { return avis; }
    public void setAvis(String avis) { this.avis = avis; }
    public LocalDateTime getDateAjout() { return dateAjout; }
    public void setDateAjout(LocalDateTime dateAjout) { this.dateAjout = dateAjout; }
}
