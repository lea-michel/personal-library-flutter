import 'dart:async';
import 'dart:io';

import 'package:bibliotheca/models/auteur.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';

import '../models/categorie.dart';
import '../models/livre.dart';

class DatabaseHelper {
  //reference to the database
  static Database? _database;

  //getter which returns the database object
  //if database doesn't exist, _initDB creates it
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('bibliotheca.db');
    return _database!;
  }

  //_initDB initializes database
  static Future<Database> _initDB(String filePath) async {
    try {
      print(
        '[DatabaseHelper] Début de l\'initialisation de la base de données',
      );

      final appDocDir = await getApplicationDocumentsDirectory();
      final dbPath = appDocDir.path;

      final path = join(dbPath, filePath);

      final directory = Directory(dirname(path));
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final db = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: _createDB,
          onUpgrade: _upgradeDB,
        ),
      );

      print('[DatabaseHelper] Database successfully opened!');
      print('[DatabaseHelper] Final path: ${db.path}');

      return db;
    } catch (e, stackTrace) {
      print('[DatabaseHelper] error init');
      print('[DatabaseHelper] Message: $e');
      print('[DatabaseHelper] Stack trace: $stackTrace');
      rethrow;
    }
  }

  static Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add server_id to existing tables
      await db.execute('ALTER TABLE auteur ADD COLUMN server_id INTEGER');
      await db.execute('ALTER TABLE categorie ADD COLUMN server_id INTEGER');
      await db.execute('ALTER TABLE livre ADD COLUMN server_id INTEGER');
    }
  }

  //creation of database tables
  static Future _createDB(Database db, int version) async {
    await db.execute('''
       CREATE TABLE auteur (
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       nom VARCHAR(255) NOT NULL,
       prenom VARCHAR(255) NOT NULL,
       mail VARCHAR(500),
       is_synced INTEGER DEFAULT 0,
       server_id INTEGER
       )
       ''');

    print('[DatabaseHelper] Table auteur created');
    await db.execute('''
       CREATE TABLE categorie (
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       libelle TEXT NOT NULL,
       is_synced INTEGER DEFAULT 0,
       server_id INTEGER
       )
       ''');
    print('[DatabaseHelper] Table categorie created');
    await db.execute('''
       CREATE TABLE livre (
       id INTEGER PRIMARY KEY AUTOINCREMENT,
       libelle VARCHAR(255) NOT NULL,
       description VARCHAR(500),
       auteur_id INTEGER NOT NULL,
       categorie_id INTEGER NOT NULL,
       is_synced INTEGER DEFAULT 0,
       server_id INTEGER
       )
       ''');
    print('[DatabaseHelper] Table livre created');
  }

  //categories
  static Future<List<Categorie>> getCategories() async {
    final db = await database;
    final maps = await db.query("categorie", columns: ["*"]);
    if (maps.isNotEmpty) {
      return maps.map((e) => Categorie.fromJson(e)).toList();
    } else {
      return [];
    }
  }

  static Future<void> updateCategorie(Categorie categorie) async {
    final db = await database;
    final data = categorie.toJson();
    data.remove('id');
    data['is_synced'] = 0;
    await db.update(
      "categorie",
      data,
      where: 'id = ?',
      whereArgs: [categorie.id],
    );
  }

  static Future<void> insertCategorie(Categorie categorie) async {
    final db = await database;
    final data = categorie.toJson();
    data['is_synced'] = 0;
    data['server_id'] = null;
    await db.insert(
      "categorie",
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> deleteCategorie(int id) async {
    final db = await database;
    await db.delete("categorie", where: 'id = ?', whereArgs: [id]);
  }

  //auteurs
  static Future<List<Auteur>> getAuteurs() async {
    final db = await database;
    final maps = await db.query("auteur", columns: ["*"]);
    if (maps.isNotEmpty) {
      return maps.map((e) => Auteur.fromJson(e)).toList();
    } else {
      return [];
    }
  }

  static Future<void> updateAuteur(Auteur auteur) async {
    final db = await database;
    final data = auteur.toJson();
    data.remove('id');
    data['is_synced'] = 0;
    await db.update("auteur", data, where: 'id = ?', whereArgs: [auteur.id]);
  }

  static Future<void> insertAuteur(Auteur auteur) async {
    final db = await database;
    final data = auteur.toJson();
    data['is_synced'] = 0;
    data['server_id'] = null;
    await db.insert(
      "auteur",
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> deleteAuteur(int id) async {
    final db = await database;
    await db.delete("auteur", where: 'id = ?', whereArgs: [id]);
  }

  //livres
  static Future<List<Livre>> getLivres() async {
    final db = await database;
    final maps = await db.query("livre", columns: ["*"]);
    if (maps.isNotEmpty) {
      return maps.map((e) => Livre.fromJson(e)).toList();
    } else {
      return [];
    }
  }

  static Future<void> updateLivre(Livre livre) async {
    final db = await database;

    final data = livre.toJson();
    data.remove("id");
    data['is_synced'] = 0;
    await db.update("livre", data, where: 'id = ?', whereArgs: [livre.id]);
  }

  static Future<void> insertLivre(Livre livre) async {
    final db = await database;
    final data = livre.toJson();
    data['is_synced'] = 0;
    data['server_id'] = null;
    await db.insert(
      "livre",
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> deleteLivre(int id) async {
    final db = await database;
    await db.delete("livre", where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Map<String, dynamic>>> getUnsyncedLivres() async {
    final db = await database;
    return await db.query('livre', where: 'is_synced= ?', whereArgs: [0]);
  }

  static Future<List<Map<String, dynamic>>> getUnsyncedCategories() async {
    final db = await database;
    return await db.query('categorie', where: 'is_synced= ?', whereArgs: [0]);
  }

  static Future<List<Map<String, dynamic>>> getUnsyncedAuteurs() async {
    final db = await database;
    return await db.query('auteur', where: 'is_synced= ?', whereArgs: [0]);
  }

  static Future<void> markLivreAsSynced(int id, int serverId) async {
    final db = await database;
    await db.update(
      'livre',
      {'is_synced': 1, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> markCategorieAsSynced(int id, int serverId) async {
    final db = await database;
    await db.update(
      'categorie',
      {'is_synced': 1, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<void> markAuteurAsSynced(int id, int serverId) async {
    final db = await database;
    await db.update(
      'auteur',
      {'is_synced': 1, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<Map<String, dynamic>?> findCategorieByServerId(
    int serverId,
  ) async {
    final db = await database;
    final results = await db.query(
      'categorie',
      where: 'server_id = ?',
      whereArgs: [serverId],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  static Future<Map<String, dynamic>?> findAuteurByServerId(
    int serverId,
  ) async {
    final db = await database;
    final results = await db.query(
      'auteur',
      where: 'server_id = ?',
      whereArgs: [serverId],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  static Future<Map<String, dynamic>?> findLivreByServerId(int serverId) async {
    final db = await database;
    final results = await db.query(
      'livre',
      where: 'server_id = ?',
      whereArgs: [serverId],
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }
}
