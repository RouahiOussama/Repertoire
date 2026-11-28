import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/contact.dart';
import 'auth_service.dart';
import 'contact_repository.dart';

class SqliteRepository implements ContactRepository {
  final Database db;
  SqliteRepository(this.db);

  Future<String> _owner() async =>
      (await AuthService.currentUser()) ?? '';

  @override
  Future<List<Contact>> lister() async {
    final owner = await _owner();
    final r = await db.query(
      'persons',
      where: 'owner_username = ?',
      whereArgs: [owner],
      orderBy: 'nom',
    );
    return r.map(Contact.fromJson).toList();
  }

  @override
  Future<Contact> ajouter(Contact c) async {
    final owner = await _owner();
    try {
      final id = await db.insert('persons', {
        'owner_username': owner,
        ...c.toJson(),
      });
      return c.copyWith(id: id);
    } on DatabaseException {
      throw Exception('Numéro déjà utilisé');
    }
  }

  @override
  Future<Contact> modifier(Contact c) async {
    final owner = await _owner();
    try {
      final rows = await db.update(
        'persons',
        c.toJson(),
        where: 'id = ? AND owner_username = ?',
        whereArgs: [c.id, owner],
      );
      if (rows == 0 && c.id != null) {
        await db.insert(
          'persons',
          {
            'id': c.id,
            'owner_username': owner,
            ...c.toJson(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      return c;
    } on DatabaseException {
      throw Exception('Numéro déjà utilisé');
    }
  }

  @override
  Future<void> supprimer(int id) async {
    final owner = await _owner();
    await db.delete(
      'persons',
      where: 'id = ? AND owner_username = ?',
      whereArgs: [id, owner],
    );
  }
}
