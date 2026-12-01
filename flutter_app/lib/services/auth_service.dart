import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import 'api_client.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
}

/// Authentification.
/// - useBackend = true  : via l'API REST (/api/auth), jeton Bearer conservé.
/// - useBackend = false : locale (SharedPreferences, mots de passe hachés).
class AuthService {
  static const _usersKey = 'users';
  static const _sessionKey = 'session';

  static String _hash(String pw) => sha256.convert(utf8.encode(pw)).toString();

  static String? validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Email obligatoire';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Email invalide';
  }

  static String? validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Mot de passe obligatoire';
    if (v.length < 6) return 'Minimum 6 caractères';
    return null;
  }

  // ---------------------------------------------------------------- API REST
  static Future<String> _saveRemoteSession(dynamic j) async {
    final map = Map<String, dynamic>.from(j as Map);
    final email = map['email'] as String;
    await ApiClient.saveSession(map['token'] as String, map['userId'] as int);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, email);
    return email;
  }

  // ------------------------------------------------------------------ Local
  static Map<String, dynamic> _users(SharedPreferences prefs) =>
      Map<String, dynamic>.from(jsonDecode(prefs.getString(_usersKey) ?? '{}'));

  static Future<String> register(String email, String password) async {
    if (useBackend) {
      try {
        final j = await ApiClient.request('POST', '/api/auth/register',
            body: {'email': email.trim().toLowerCase(), 'password': password},
            auth: false);
        return await _saveRemoteSession(j);
      } on ApiException catch (e) {
        throw AuthException(e.message);
      }
    }
    final prefs = await SharedPreferences.getInstance();
    final users = _users(prefs);
    final key = email.trim().toLowerCase();
    if (users.containsKey(key)) {
      throw AuthException('Cet email est déjà utilisé');
    }
    users[key] = _hash(password);
    await prefs.setString(_usersKey, jsonEncode(users));
    await prefs.setString(_sessionKey, key);
    return key;
  }

  static Future<String> login(String email, String password) async {
    if (useBackend) {
      try {
        final j = await ApiClient.request('POST', '/api/auth/login',
            body: {'email': email.trim().toLowerCase(), 'password': password},
            auth: false);
        return await _saveRemoteSession(j);
      } on ApiException catch (e) {
        throw AuthException(e.message);
      }
    }
    final prefs = await SharedPreferences.getInstance();
    final users = _users(prefs);
    final key = email.trim().toLowerCase();
    if (!users.containsKey(key)) {
      throw AuthException('Utilisateur introuvable');
    }
    if (users[key] != _hash(password)) {
      throw AuthException('Mot de passe incorrect');
    }
    await prefs.setString(_sessionKey, key);
    return key;
  }

  /// Session active ? En mode API, il faut aussi un jeton présent.
  static Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionKey);
    if (email == null) return null;
    if (useBackend && await ApiClient.token() == null) return null;
    return email;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    await ApiClient.clearSession();
  }
}
