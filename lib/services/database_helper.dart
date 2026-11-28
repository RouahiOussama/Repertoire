import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

void _initDatabaseFactory() {
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

Future<void> _createUsersTable(Database db) async {
  await db.execute(
    'CREATE TABLE IF NOT EXISTS users('
    'id INTEGER PRIMARY KEY AUTOINCREMENT, '
    'prenom TEXT, nom TEXT, '
    'username TEXT UNIQUE, '
    'password TEXT)',
  );

  final count = await db.rawQuery('SELECT COUNT(*) FROM users');
  final total = (count.first.values.first as int?) ?? 0;
  if (total == 0) {
    await db.insert('users', {
      'prenom': 'Admin',
      'nom': 'User',
      'username': 'admin@email.com',
      'password': 'password123',
    });
  }
}

Future<Database> openUsersDb() async {
  _initDatabaseFactory();
  final path = kIsWeb ? 'users.db' : join(await getDatabasesPath(), 'users.db');
  return openDatabase(
    path,
    version: 1,
    onCreate: (db, v) => _createUsersTable(db),
  );
}

Future<void> _createPersonsTable(Database db) async {
  await db.execute(
    'CREATE TABLE IF NOT EXISTS persons('
    'id INTEGER PRIMARY KEY AUTOINCREMENT, '
    'owner_username TEXT NOT NULL, '
    'nom TEXT, prenom TEXT, '
    'telephone TEXT, '
    'UNIQUE(owner_username, telephone))',
  );

  final count = await db.rawQuery('SELECT COUNT(*) FROM persons');
  final total = (count.first.values.first as int?) ?? 0;
  if (total == 0) {
    await db.insert('persons', {
      'owner_username': 'admin@email.com',
      'nom': 'Trabelsi',
      'prenom': 'Sami',
      'telephone': '98 123 456',
    });
    await db.insert('persons', {
      'owner_username': 'admin@email.com',
      'nom': 'Gharbi',
      'prenom': 'Leila',
      'telephone': '22 456 789',
    });
    await db.insert('persons', {
      'owner_username': 'admin@email.com',
      'nom': 'Mejri',
      'prenom': 'Youssef',
      'telephone': '55 987 654',
    });
  }
}

Future<void> _upgradePersonsTable(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 3) {
    final cols = await db.rawQuery('PRAGMA table_info(persons)');
    final hasOwner = cols.any((c) => c['name'] == 'owner_username');
    if (cols.isNotEmpty && !hasOwner) {
      final oldRows = await db.query('persons');
      await db.execute('DROP TABLE IF EXISTS persons');
      await _createPersonsTable(db);
      for (final r in oldRows) {
        await db.insert(
          'persons',
          {
            'owner_username': 'admin@email.com',
            'nom': r['nom'],
            'prenom': r['prenom'],
            'telephone': r['telephone'],
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      return;
    }
  }
  await _createPersonsTable(db);
}

Future<Database> openDb() async {
  _initDatabaseFactory();
  final path =
      kIsWeb ? 'contacts.db' : join(await getDatabasesPath(), 'contacts.db');
  return openDatabase(
    path,
    version: 3,
    onCreate: (db, v) => _createPersonsTable(db),
    onUpgrade: _upgradePersonsTable,
  );
}
