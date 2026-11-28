import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/contact.dart';
import 'auth_service.dart';
import 'contact_repository.dart';

class SessionExpiree implements Exception {}

class RestRepository implements ContactRepository {
  static const Duration _timeout = Duration(seconds: 3);

  static String get base {
    if (kIsWeb) return 'http://127.0.0.1:8000/personnes';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/personnes';
    }
    return 'http://127.0.0.1:8000/personnes';
  }

  Future<Map<String, String>> _headers() async {
    final jwt = await AuthService.token();
    return {
      'Content-Type': 'application/json',
      if (jwt != null) 'Authorization': 'Bearer $jwt',
    };
  }

  dynamic _decode(http.Response r) => json.decode(utf8.decode(r.bodyBytes));

  void _checkAuth(http.Response r) {
    if (r.statusCode == 401) throw SessionExpiree();
  }

  @override
  Future<List<Contact>> lister() async {
    final r = await http
        .get(Uri.parse(base), headers: await _headers())
        .timeout(_timeout);
    _checkAuth(r);
    if (r.statusCode != 200) {
      throw Exception('Erreur serveur');
    }
    return (_decode(r) as List).map((j) => Contact.fromJson(j)).toList();
  }

  @override
  Future<Contact> ajouter(Contact c) async {
    final r = await http
        .post(
          Uri.parse(base),
          headers: await _headers(),
          body: json.encode(c.toJson()),
        )
        .timeout(_timeout);
    _checkAuth(r);
    final b = _decode(r);
    if (r.statusCode != 200 && r.statusCode != 201) {
      throw Exception(b['detail'] ?? 'Erreur lors de l\'ajout');
    }
    return Contact.fromJson(b);
  }

  @override
  Future<Contact> modifier(Contact c) async {
    final r = await http
        .put(
          Uri.parse('$base/${c.id}'),
          headers: await _headers(),
          body: json.encode(c.toJson()),
        )
        .timeout(_timeout);
    _checkAuth(r);
    final b = _decode(r);
    if (r.statusCode != 200) {
      throw Exception(b['detail'] ?? 'Erreur lors de la modification');
    }
    return Contact.fromJson(b);
  }

  @override
  Future<void> supprimer(int id) async {
    final r = await http
        .delete(Uri.parse('$base/$id'), headers: await _headers())
        .timeout(_timeout);
    _checkAuth(r);
    if (r.statusCode != 200) throw Exception('Suppression impossible');
  }
}
