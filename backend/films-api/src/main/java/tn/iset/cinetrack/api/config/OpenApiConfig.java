package tn.iset.cinetrack.api.config;

import io.swagger.v3.oas.annotations.OpenAPIDefinition;
import io.swagger.v3.oas.annotations.enums.SecuritySchemeType;
import io.swagger.v3.oas.annotations.info.Info;
import io.swagger.v3.oas.annotations.security.SecurityScheme;
import org.springframework.context.annotation.Configuration;

@Configuration
@OpenAPIDefinition(info = @Info(
        title = "CineTrack - API REST Films",
        version = "1.0",
        description = "API REST de gestion des films et séries d'un utilisateur "
                + "(statuts avoir / encours / vu, note et avis personnels). "
                + "Les endpoints /api/films sont protégés par un jeton Bearer obtenu via /api/auth."))
@SecurityScheme(name = "bearerAuth", type = SecuritySchemeType.HTTP, scheme = "bearer", bearerFormat = "Token HMAC")
public class OpenApiConfig {
}
