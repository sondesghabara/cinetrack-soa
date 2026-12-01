import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/media.dart';

class TmdbException implements Exception {
  final String message;
  TmdbException(this.message);
}

/// Accès à l'API TMDB (The Movie Database).
/// Sans clé API, des données de démonstration sont utilisées.
class TmdbService {
  static const _base = 'https://api.themoviedb.org/3';

  static Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$_base$path').replace(queryParameters: {
        'api_key': tmdbApiKey,
        'language': 'fr-FR',
        ...?query,
      });

  static Future<dynamic> _get(Uri uri) async {
    try {
      final r = await http.get(uri).timeout(const Duration(seconds: 15));
      if (r.statusCode == 401) {
        throw TmdbException('Clé API TMDB invalide (voir lib/config.dart)');
      }
      if (r.statusCode != 200) {
        throw TmdbException('Erreur du serveur (${r.statusCode})');
      }
      return jsonDecode(utf8.decode(r.bodyBytes));
    } on TmdbException {
      rethrow;
    } catch (_) {
      throw TmdbException('Connexion impossible. Vérifiez votre Internet.');
    }
  }

  static List<Media> _parse(dynamic data, {String? type}) =>
      ((data['results'] ?? []) as List)
          .map((e) =>
              Media.tryParse(Map<String, dynamic>.from(e), defaultType: type))
          .whereType<Media>()
          .toList();

  static Future<List<Media>> trending() async {
    if (demoMode) return _demo;
    return _parse(await _get(_uri('/trending/all/week')));
  }

  static Future<List<Media>> popularMovies() async {
    if (demoMode) return _demo.where((m) => m.type == 'movie').toList();
    return _parse(await _get(_uri('/movie/popular')), type: 'movie');
  }

  static Future<List<Media>> popularTv() async {
    if (demoMode) return _demo.where((m) => m.type == 'tv').toList();
    return _parse(await _get(_uri('/tv/popular')), type: 'tv');
  }

  static Future<List<Media>> search(String query) async {
    if (demoMode) {
      final q = query.toLowerCase();
      return _demo.where((m) => m.title.toLowerCase().contains(q)).toList();
    }
    return _parse(await _get(
        _uri('/search/multi', {'query': query, 'include_adult': 'false'})));
  }

  static Future<MediaDetails> details(Media m) async {
    if (demoMode) return const MediaDetails(genres: ['Démo']);
    final j = await _get(_uri('/${m.type}/${m.id}')) as Map<String, dynamic>;
    final genres = ((j['genres'] ?? []) as List)
        .map((g) => (g as Map)['name'] as String)
        .toList();
    String? duration;
    if (m.type == 'movie') {
      final r = j['runtime'];
      if (r is int && r > 0) {
        duration = '${r ~/ 60}h ${(r % 60).toString().padLeft(2, '0')}';
      }
    } else {
      final n = j['number_of_seasons'];
      if (n is int && n > 0) duration = '$n saison${n > 1 ? 's' : ''}';
    }
    return MediaDetails(genres: genres, duration: duration);
  }

  // ---------- Données de démonstration (sans clé API) ----------
  static const List<Media> _demo = [
    Media(id: 27205, type: 'movie', title: 'Inception', year: '2010', voteAverage: 8.4,
        overview: 'Un voleur qui s\'infiltre dans les rêves doit cette fois implanter une idée dans l\'esprit d\'un héritier.'),
    Media(id: 157336, type: 'movie', title: 'Interstellar', year: '2014', voteAverage: 8.4,
        overview: 'Des explorateurs traversent un trou de ver pour tenter de sauver l\'humanité.'),
    Media(id: 155, type: 'movie', title: 'The Dark Knight', year: '2008', voteAverage: 8.5,
        overview: 'Batman affronte le Joker, un criminel qui plonge Gotham dans le chaos.'),
    Media(id: 496243, type: 'movie', title: 'Parasite', year: '2019', voteAverage: 8.5,
        overview: 'Une famille pauvre s\'immisce peu à peu dans la vie d\'une riche famille.'),
    Media(id: 438631, type: 'movie', title: 'Dune', year: '2021', voteAverage: 7.8,
        overview: 'Paul Atréides part sur la planète Arrakis pour protéger l\'avenir de sa famille.'),
    Media(id: 1396, type: 'tv', title: 'Breaking Bad', year: '2008', voteAverage: 8.9,
        overview: 'Un professeur de chimie atteint d\'un cancer se lance dans la fabrication de drogue.'),
    Media(id: 70523, type: 'tv', title: 'Dark', year: '2017', voteAverage: 8.4,
        overview: 'La disparition d\'un enfant révèle les secrets de quatre familles et du temps.'),
    Media(id: 100088, type: 'tv', title: 'The Last of Us', year: '2023', voteAverage: 8.6,
        overview: 'Vingt ans après l\'effondrement de la civilisation, un survivant escorte une adolescente.'),
  ];
}
