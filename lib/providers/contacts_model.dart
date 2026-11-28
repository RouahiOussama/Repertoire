import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact.dart';
import '../services/contact_repository.dart';
import '../services/rest_repository.dart';

class ContactsModel extends ChangeNotifier {
  final ContactRepository repo;
  final ContactRepository? localFallback;

  ContactsModel(this.repo, {this.localFallback});

  List<Contact> items = [];
  bool loading = false;
  bool online = false;
  bool sessionExpiree = false;
  String? error;
  String query = '';

  List<Contact> get visibles =>
      query.isEmpty ? items : chercher(items, query);

  bool _isNetworkError(Object e) {
    final s = e.toString();
    return e is TimeoutException ||
        e is http.ClientException ||
        s.contains('SocketException') ||
        s.contains('Connection refused') ||
        s.contains('Failed host lookup') ||
        s.contains('XMLHttpRequest');
  }

  Future<void> charger() async {
    loading = true;
    error = null;
    sessionExpiree = false;
    notifyListeners();

    try {
      items = await repo.lister();
      online = repo is RestRepository;
    } on SessionExpiree {
      if (localFallback != null) {
        items = await localFallback!.lister();
        online = false;
      } else {
        sessionExpiree = true;
      }
    } catch (e) {
      if (localFallback != null && _isNetworkError(e)) {
        items = await localFallback!.lister();
        online = false;
      } else {
        error = e.toString().replaceFirst('Exception: ', '');
      }
    }

    loading = false;
    notifyListeners();
  }

  Future<void> ajouter(Contact c) async {
    error = null;
    try {
      final created = await repo.ajouter(c);
      items = [...items, created]..sort((a, b) => a.nom.compareTo(b.nom));
      online = repo is RestRepository;
      if (localFallback != null) {
        try {
          await localFallback!.ajouter(created);
        } catch (_) {}
      }
      notifyListeners();
    } on SessionExpiree {
      sessionExpiree = true;
      notifyListeners();
      rethrow;
    } catch (e) {
      if (localFallback != null && _isNetworkError(e)) {
        final created = await localFallback!.ajouter(c);
        items = [...items, created]..sort((a, b) => a.nom.compareTo(b.nom));
        online = false;
        notifyListeners();
      } else {
        error = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> modifier(Contact c) async {
    error = null;
    try {
      final updated = await repo.modifier(c);
      final idx = items.indexWhere((e) => e.id == updated.id);
      if (idx != -1) {
        items[idx] = updated;
      }
      online = repo is RestRepository;
      if (localFallback != null) {
        try {
          await localFallback!.modifier(updated);
        } catch (_) {}
      }
      notifyListeners();
    } on SessionExpiree {
      sessionExpiree = true;
      notifyListeners();
      rethrow;
    } catch (e) {
      if (localFallback != null && _isNetworkError(e)) {
        final updated = await localFallback!.modifier(c);
        final idx = items.indexWhere((e) => e.id == updated.id);
        if (idx != -1) {
          items[idx] = updated;
        }
        online = false;
        notifyListeners();
      } else {
        error = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
        rethrow;
      }
    }
  }

  Future<void> supprimer(int id) async {
    error = null;
    try {
      await repo.supprimer(id);
      items.removeWhere((c) => c.id == id);
      if (localFallback != null) {
        try {
          await localFallback!.supprimer(id);
        } catch (_) {}
      }
      notifyListeners();
    } on SessionExpiree {
      sessionExpiree = true;
      notifyListeners();
      rethrow;
    } catch (e) {
      if (localFallback != null && _isNetworkError(e)) {
        await localFallback!.supprimer(id);
        items.removeWhere((c) => c.id == id);
        online = false;
        notifyListeners();
      } else {
        error = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
        rethrow;
      }
    }
  }

  void rechercher(String q) {
    query = q;
    notifyListeners();
  }

  void vider() {
    items = [];
    query = '';
    error = null;
    sessionExpiree = false;
    notifyListeners();
  }
}

class ThemeModel extends ChangeNotifier {
  ThemeMode mode = ThemeMode.system;
  Locale locale = const Locale('fr');

  Future<void> chargerPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString('theme') ?? 'system';
    mode = t == 'dark'
        ? ThemeMode.dark
        : (t == 'light' ? ThemeMode.light : ThemeMode.system);
    final lang = prefs.getString('locale') ?? 'fr';
    locale = Locale(lang);
    notifyListeners();
  }

  Future<void> basculerTheme() async {
    mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', mode == ThemeMode.dark ? 'dark' : 'light');
  }

  Future<void> basculerLangue() async {
    locale = locale.languageCode == 'fr'
        ? const Locale('ar')
        : const Locale('fr');
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', locale.languageCode);
  }
}
