package tn.iset.cinetrack.api.dto;

public record AuthResponse(String token, Long userId, String email) {
}
