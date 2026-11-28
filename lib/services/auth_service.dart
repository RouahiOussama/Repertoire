import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database_helper.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const Duration _timeout = Duration(seconds: 3);
  static String? _currentUserCache;

  static String get base {
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  static Future<String?> token() async => await _storage.read(key: 'jwt');

  static Future<String?> currentUser() async {
    _currentUserCache ??= await _storage.read(key: 'current_user');
    return _currentUserCache;
  }

  static Future<void> logout() async {
    _currentUserCache = null;
    await _storage.delete(key: 'jwt');
    await _storage.delete(key: 'current_user');
  }

  static Future<void> _setSession(String email, String token) async {
    _currentUserCache = email;
    await _storage.write(key: 'current_user', value: email);
    await _storage.write(key: 'jwt', value: token);
  }

  static Future<void> login(String u, String p) async {
    final email = u.trim().toLowerCase();
    try {
      final r = await http
          .post(
            Uri.parse('$base/login'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'username': email, 'password': p}),
          )
          .timeout(_timeout);

      if (r.statusCode != 200) {
        final b = json.decode(utf8.decode(r.bodyBytes));
        throw Exception(b['detail'] ?? 'Identifiants invalides');
      }
      final tok = json.decode(utf8.decode(r.bodyBytes))['token'] as String;
      await _setSession(email, tok);
    } on http.ClientException {
      await _offlineLogin(email, p);
    } on TimeoutException {
      await _offlineLogin(email, p);
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused')) {
        await _offlineLogin(email, p);
      } else {
        rethrow;
      }
    }
  }

  static Future<void> _offlineLogin(String email, String p) async {
    final db = await openUsersDb();
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [email, p],
    );
    if (rows.isNotEmpty) {
      await _setSession(email, 'offline-session');
      return;
    }
    throw Exception('Identifiants invalides');
  }

  static Future<void> register({
    required String prenom,
    required String nom,
    required String username,
    required String password,
  }) async {
    final email = username.trim().toLowerCase();

    try {
      final r = await http
          .post(
            Uri.parse('$base/register'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'prenom': prenom,
              'nom': nom,
              'username': email,
              'password': password,
            }),
          )
          .timeout(_timeout);

      if (r.statusCode != 201 && r.statusCode != 200) {
        final b = json.decode(utf8.decode(r.bodyBytes));
        throw Exception(b['detail'] ?? 'Erreur d\'inscription');
      }
    } on http.ClientException {
      // Serveur hors ligne : on continue l'enregistrement dans users.db local
    } on TimeoutException {
      // Délai dépassé : on continue l'enregistrement dans users.db local
    } catch (e) {
      if (!e.toString().contains('SocketException') &&
          !e.toString().contains('Connection refused')) {
        rethrow;
      }
    }

    // Sauvegarde locale dans users.db (pour fonctionnement hors ligne et traçabilité)
    try {
      final db = await openUsersDb();
      final existing = await db.query(
        'users',
        where: 'username = ?',
        whereArgs: [email],
      );
      if (existing.isNotEmpty) {
        throw Exception('Cet email est déjà utilisé');
      }
      await db.insert(
        'users',
        {
          'prenom': prenom,
          'nom': nom,
          'username': email,
          'password': password,
        },
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    } catch (e) {
      if (e.toString().contains('Cet email est déjà utilisé')) {
        rethrow;
      }
    }
  }
}
