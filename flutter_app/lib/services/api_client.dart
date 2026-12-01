import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';

class ApiException implements Exception {
  final int status;
  final String message;
  ApiException(this.status, this.message);
}

/// Client HTTP de l'API REST : ajoute le jeton Bearer et traduit les erreurs.
class ApiClient {
  static const _tokenKey = 'api_token';
  static const _userIdKey = 'api_user_id';

  static Future<String?> token() async =>
      (await SharedPreferences.getInstance()).getString(_tokenKey);

  static Future<int?> userId() async =>
      (await SharedPreferences.getInstance()).getInt(_userIdKey);

  static Future<void> saveSession(String token, int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setInt(_userIdKey, userId);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
  }

  static Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool auth = true,
  }) async {
    final uri = Uri.parse('$apiBaseUrl$path').replace(queryParameters: query);
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final t = await token();
      if (t != null) headers['Authorization'] = 'Bearer $t';
    }
    final encoded = body == null ? null : jsonEncode(body);
    final Future<http.Response> future = switch (method) {
      'GET' => http.get(uri, headers: headers),
      'POST' => http.post(uri, headers: headers, body: encoded),
      'PUT' => http.put(uri, headers: headers, body: encoded),
      'DELETE' => http.delete(uri, headers: headers),
      _ => throw ArgumentError('Méthode HTTP inconnue : $method'),
    };

    http.Response r;
    try {
      r = await future.timeout(const Duration(seconds: 15));
    } catch (_) {
      throw ApiException(
          0, 'Serveur injoignable. Vérifiez que l\'API REST est démarrée.');
    }

    final text = utf8.decode(r.bodyBytes);
    if (r.statusCode >= 200 && r.statusCode < 300) {
      return text.isEmpty ? null : jsonDecode(text);
    }

    var message = 'Erreur (${r.statusCode})';
    try {
      final j = jsonDecode(text);
      if (j is Map && j['message'] is String && (j['message'] as String).isNotEmpty) {
        message = j['message'] as String;
      }
    } catch (_) {}
    if (r.statusCode == 401 && auth) {
      await clearSession(); // jeton expiré : on repassera par la connexion
      message = 'Session expirée, veuillez vous reconnecter';
    }
    throw ApiException(r.statusCode, message);
  }
}
