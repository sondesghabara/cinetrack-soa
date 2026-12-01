# CineTrack - application Flutter

Voir le README à la racine du projet complet (démarrage de l'API REST et du service SOAP).

## Lancer
    flutter create .        (une seule fois)
    flutter pub get
    flutter run -d chrome

`lib/config.dart` :
- `tmdbApiKey` : clé API TMDB
- `useBackend` : true = API REST + SOAP, false = mode local
- `apiBaseUrl` / `soapUrl` : adresses des services (10.0.2.2 pour l'émulateur Android)
