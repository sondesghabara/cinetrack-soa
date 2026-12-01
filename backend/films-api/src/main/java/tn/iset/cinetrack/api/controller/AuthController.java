package tn.iset.cinetrack.api.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.Optional;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;
import tn.iset.cinetrack.api.dto.AuthResponse;
import tn.iset.cinetrack.api.dto.LoginRequest;
import tn.iset.cinetrack.api.dto.RegisterRequest;
import tn.iset.cinetrack.api.model.Utilisateur;
import tn.iset.cinetrack.api.repository.UtilisateurRepository;
import tn.iset.cinetrack.api.security.TokenService;

@RestController
@RequestMapping("/api/auth")
@Tag(name = "Authentification", description = "Inscription et connexion, retourne un jeton Bearer")
public class AuthController {

    private final UtilisateurRepository users;
    private final TokenService tokens;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    public AuthController(UtilisateurRepository users, TokenService tokens) {
        this.users = users;
        this.tokens = tokens;
    }

    @Operation(summary = "Créer un compte", description = "201 si créé, 409 si l'email existe déjà, 400 si invalide")
    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@Valid @RequestBody RegisterRequest req) {
        String email = req.email().trim().toLowerCase();
        if (users.existsByEmail(email)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Cet email est déjà utilisé");
        }
        Utilisateur u = new Utilisateur();
        u.setEmail(email);
        u.setMotDePasse(encoder.encode(req.password()));
        users.save(u);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(new AuthResponse(tokens.create(u.getId()), u.getId(), email));
    }

    @Operation(summary = "Se connecter", description = "200 avec jeton, 401 si identifiants incorrects")
    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest req) {
        String email = req.email().trim().toLowerCase();
        Optional<Utilisateur> user = users.findByEmail(email);
        if (user.isEmpty() || !encoder.matches(req.password(), user.get().getMotDePasse())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Email ou mot de passe incorrect");
        }
        Utilisateur u = user.get();
        return new AuthResponse(tokens.create(u.getId()), u.getId(), u.getEmail());
    }
}
