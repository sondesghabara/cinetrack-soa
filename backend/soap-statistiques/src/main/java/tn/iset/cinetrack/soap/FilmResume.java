package tn.iset.cinetrack.soap;

/** Statut et note d'un film, tels que renvoyés par l'API REST. */
public record FilmResume(String statut, int note) {
}
