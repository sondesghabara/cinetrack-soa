/// Clé API TMDB (v3). Créez un compte gratuit sur https://www.themoviedb.org
/// puis : Paramètres > API > "Clé d'API". Collez-la ici entre les guillemets.
///
/// Si la clé est vide, l'application fonctionne en MODE DÉMO
/// (quelques films/séries intégrés, sans affiches).
const String tmdbApiKey = '';

bool get demoMode => tmdbApiKey.trim().isEmpty;

// ---------------- Volet SOA (étape 2) ----------------
/// true  : l'application utilise l'API REST (films-api) et le service SOAP.
/// false : mode 100 % local (SharedPreferences), comme à l'étape 1.
const bool useBackend = true;

/// URL de l'API REST.
/// Chrome / Windows : localhost. Émulateur Android : http://10.0.2.2:8080.
/// Téléphone réel : l'adresse IP du PC (ex. http://192.168.1.10:8080).
const String apiBaseUrl = 'http://localhost:8080';

/// URL du service SOAP StatistiquesFilms (même remarque pour l'adresse).
const String soapUrl = 'http://localhost:8081/ws/statistiques';
