import '../models/contact.dart';

abstract class ContactRepository {
  Future<List<Contact>> lister();
  Future<Contact> ajouter(Contact c);
  Future<Contact> modifier(Contact c);
  Future<void> supprimer(int id);
}

class InMemoryRepository implements ContactRepository {
  final _data = <Contact>[];
  int _next = 1;

  @override
  Future<List<Contact>> lister() async => List.of(_data);

  @override
  Future<Contact> ajouter(Contact c) async {
    final x = c.copyWith(id: _next++);
    _data.add(x);
    return x;
  }

  @override
  Future<Contact> modifier(Contact c) async {
    final idx = _data.indexWhere((e) => e.id == c.id);
    if (idx != -1) {
      _data[idx] = c;
    }
    return c;
  }

  @override
  Future<void> supprimer(int id) async =>
      _data.removeWhere((c) => c.id == id);
}
