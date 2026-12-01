# CineTrack - Projet complet (Flutter + SOA)

Atelier Framework Cross-Platform et Atelier SOA - ISET Tataouine - DSI-3

## Contenu
| Dossier | Rôle |
|---|---|
| `flutter_app/` | Application mobile Flutter (client) |
| `backend/films-api/` | API REST Spring Boot : authentification, CRUD /api/films, OpenAPI |
| `backend/soap-statistiques/` | Service SOAP JAX-WS `StatistiquesFilms` |
| `tests/postman/` | Collection Postman (REST + SOAP) |
| `tests/soapui/` | Enveloppes et guide SoapUI |
| `docs/` | WSDL et OpenAPI exportés |

## Prérequis
- JDK 17 ou plus (`java -version`)
- Maven 3.9 ou plus (`mvn -v`)
- Flutter (`flutter doctor`)

## Démarrage (3 terminaux)

**1. API REST** (port 8080)

    cd backend/films-api
    mvn spring-boot:run

Swagger UI : http://localhost:8080/swagger-ui.html

**2. Service SOAP** (port 8081, après l'API REST)

    cd backend/soap-statistiques
    mvn compile exec:java

WSDL : http://localhost:8081/ws/statistiques?wsdl

**3. Application Flutter**

    cd flutter_app
    flutter create .
    flutter pub get
    flutter run -d chrome

Renseigner la clé TMDB dans `flutter_app/lib/config.dart` (sinon mode démo).

## Architecture
Flutter  --REST (JSON + jeton Bearer)-->  films-api  <--REST interne (X-Service-Key)--  soap-statistiques
Flutter  --SOAP (HTTP POST enveloppe XML)------------------------------------------>  soap-statistiques

## Sécurité
- /api/auth/** : public (inscription, connexion)
- /api/films/** : en-tête `Authorization: Bearer <jeton>` obligatoire (401 sinon)
- /api/internal/** : réservé au service SOAP (clé `X-Service-Key`)

## Tests
- Postman : importer `tests/postman/CineTrack.postman_collection.json` puis « Run collection »
- SoapUI : voir `tests/soapui/README-SoapUI.md`
