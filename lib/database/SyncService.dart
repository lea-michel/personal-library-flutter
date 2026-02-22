import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

import 'DatabaseHelper.dart';

class SyncService {
  //URL for Android emulator
  static const String baseUrl = 'http://10.0.2.2:8080/api';

  //Singleton
  static final SyncService _instance = SyncService._internal();

  factory SyncService() => _instance;

  SyncService._internal();

  Timer? _timer;
  bool _isSyncing = false;

  //get all categories from API and save them locally
  Future<void> pullCategoriesFromAPI() async {
    try {
      final db = await DatabaseHelper.database;
      var url = Uri.parse('$baseUrl/categories');
      var response = await http.get(url).timeout(Duration(seconds: 10));

      if (response.statusCode != 200) {
        print('Erreur PULL categories:  ${response.statusCode}');
        return;
      }

      List<dynamic> serveurCategories = json.decode(response.body);

      for (final cat in serveurCategories) {
        final serverId = cat['id'];
        final local = await DatabaseHelper.findCategorieByServerId(serverId);

        if (local == null) {
          await db.insert('categorie', {
            'server_id': serverId,
            'libelle': cat['libelle'],
            'is_synced': 1,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        } else {
          if (local['is_synced'] == 0)
            continue; // to not delete local modifications
          await db.update(
            'categorie',
            {'libelle': cat['libelle'], 'is_synced': 1},
            where: 'id = ?',
            whereArgs: [cat['id']],
          );
        }
      }

      print('Pull categories OK');
    } catch (e) {
      print('Error during categories pull: $e');
    }
  }

  //send local categories to API
  Future<void> pushCategoriesToAPI() async {
    try {
      final unsyncedCategories = await DatabaseHelper.getUnsyncedCategories();

      if (unsyncedCategories.isEmpty) {
        return;
      }

      for (final cat in unsyncedCategories) {
        if (cat['server_id'] == null) {
          await _createCategory(cat);
        } else {
          await _updateCategory(cat);
        }
      }
    } catch (e) {
      print('Error categories push: $e');
    }
  }

  //get all authors from API and save them locally
  Future<void> pullAuteursFromAPI() async {
    try {
      final db = await DatabaseHelper.database;
      var url = Uri.parse('$baseUrl/auteurs');
      var response = await http.get(url).timeout(Duration(seconds: 10));

      if (response.statusCode != 200) {
        print('Error authors PULL');
        return;
      }

      List<dynamic> serveurAuteurs = json.decode(response.body);

      for (final auteur in serveurAuteurs) {
        final serverId = auteur['id'];
        final local = await DatabaseHelper.findAuteurByServerId(serverId);

        if (local == null) {
          await db.insert('auteur', {
            'server_id': serverId,
            'nom': auteur['nom'],
            'prenom': auteur['prenom'],
            'mail': auteur['mail'],
            'is_synced': 1,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        } else {
          if (local['is_synced'] == 0) continue;
          await db.update(
            'auteur',
            {
              'nom': auteur['nom'],
              'prenom': auteur['prenom'],
              'mail': auteur['mail'],
              'is_synced': 1,
            },
            where: 'id = ?',
            whereArgs: [auteur['id']],
          );
        }
      }

      print('Pull auteurs OK');
    } catch (e) {
      print('Erreur lors de la synchronisation PULL des auteurs: $e');
    }
  }

  // send local authors to API
  Future<void> pushAuteursToAPI() async {
    try {
      final unsyncedAuteurs = await DatabaseHelper.getUnsyncedAuteurs();

      if (unsyncedAuteurs.isEmpty) {
        print('Aucun auteur à synchroniser');
        return;
      }

      for (final auteur in unsyncedAuteurs) {
        if (auteur['server_id'] == null) {
          await _createAuteur(auteur);
        } else {
          await _updateAuteur(auteur);
        }
      }
    } catch (e) {
      print('Error push authors : $e');
    }
  }

  // get books from API
  Future<void> pullLivresFromAPI() async {
    try {
      final db = await DatabaseHelper.database;
      var url = Uri.parse('$baseUrl/livres');
      var response = await http.get(url).timeout(Duration(seconds: 10));

      if (response.statusCode != 200) {
        print('Erreur PULL livres');
        return;
      }

      List<dynamic> serveurLivres = json.decode(response.body);

      for (final livre in serveurLivres) {
        final serverId = livre['id'];
        final local = await DatabaseHelper.findLivreByServerId(serverId);

        if (local == null) {
          await db.insert('livre', {
            'libelle': livre['libelle'],
            'description': livre['description'],
            'categorie_id': livre['categorie']['id'],
            'auteur_id': livre['auteur']['id'],
            'is_synced': 1,
            'server_id': serverId,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        } else {
          //exists locally
          if (local['is_synced'] == 0) continue;
          await db.update(
            'livre',
            {
              'libelle': livre['libelle'],
              'description': livre['description'],
              'categorie_id': livre['categorie']['id'],
              'auteur_id': livre['auteur']['id'],
              'is_synced': 1,
            },
            where: 'id = ?',
            whereArgs: [livre['id']],
          );
        }
      }
    } catch (e) {
      print('Erreur PULL livres: $e');
    }
  }

  //send local books to API
  Future<void> pushLivresToAPI() async {
    try {
      final unsyncedLivres = await DatabaseHelper.getUnsyncedLivres();

      if (unsyncedLivres.isEmpty) {
        print('Aucun livre à synchroniser');
        return;
      }

      for (final livre in unsyncedLivres) {
        if (livre['server_id'] == null) {
          await _createLivre(livre);
        } else {
          await _updateLivre(livre);
        }
      }
    } catch (e) {
      print('Erreur lors du push des livres: $e');
    }
  }

  //synchronisation complète bidirectionnelle
  Future<void> fullSync() async {
    if (_isSyncing) {
      print('Synchronisation en cours...');
      return;
    }

    // Check Internet
    if (!await _hasInternet()) {
      print('Pas de connexion');
      return;
    }

    _isSyncing = true;

    print('Début de la synchronisation ...');
    try {
      //get remote data
      await pullCategoriesFromAPI();
      await pullAuteursFromAPI();
      await pullLivresFromAPI();

      //send local modifications
      await pushCategoriesToAPI();
      await pushAuteursToAPI();
      await pushLivresToAPI();

      print('Sync completed');
    } catch (e) {
      print('Error sync : $e');
    } finally {
      _isSyncing = false;
    }
  }

  Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(Duration(seconds: 5));
      return result.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void startAutoSync({Duration interval = const Duration(minutes: 5)}) {
    stopSync();
    fullSync();
    _timer = Timer.periodic(interval, (timer) {
      print('Timer - Sync complète...');
      fullSync();
    });
  }

  void stopSync() {
    _timer?.cancel();
    _timer = null;
    print('Auto-sync arrêtée');
  }

  bool isActive() => _timer?.isActive ?? false;

  Future<void> _createCategory(Map<String, dynamic> cat) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/categories'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'libelle': cat['libelle']}),
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final serverData = json.decode(response.body);
        final serverId = serverData['id'];
        await DatabaseHelper.markCategorieAsSynced(cat['id'], serverId);
        print('Catégorie créée: ${cat['libelle']}');
      } else {
        print('Erreur CREATE catégorie');
      }
    } catch (e) {
      print('Exception Create categoie API: $e');
    }
  }

  Future<void> _updateCategory(Map<String, dynamic> cat) async {
    try {
      final serverId = cat['server_id'];

      final response = await http
          .put(
            Uri.parse('$baseUrl/categories/$serverId'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'libelle': cat['libelle']}),
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final db = await DatabaseHelper.database;
        await db.update(
          'categorie',
          {'is_synced': 1},
          where: 'id = ?',
          whereArgs: [cat['id']],
        );

        print('Catégorie mise à jour: ${cat['libelle']}');
      } else if (response.statusCode == 404) {
        print('Catégorie $serverId introuvable sur serveur, recréation...');
        //remote category loss
        final db = await DatabaseHelper.database;
        await db.update(
          'categorie',
          {'server_id': null}, // Reset server_id
          where: 'id = ?',
          whereArgs: [cat['id']],
        );
        await _createCategory(cat);
      } else {
        print('Erreur UPDATE catégorie ${cat['id']}');
      }
    } catch (e) {
      print('Exception UPDATE categorie: $e');
    }
  }

  Future<void> _createAuteur(Map<String, dynamic> auteur) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auteurs'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'nom': auteur['nom'],
              'prenom': auteur['prenom'],
              'mail': auteur['mail'],
            }),
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final serverData = json.decode(response.body);
        final serverId = serverData['id'];
        await DatabaseHelper.markAuteurAsSynced(auteur['id'], serverId);
        print('Auteur créé: ${auteur['nom']}');
      } else {
        print('Erreur CREATE auteur');
      }
    } catch (e) {
      print('Exception CREATE auteur: $e');
    }
  }

  Future<void> _updateAuteur(Map<String, dynamic> auteur) async {
    try {
      final serverId = auteur['server_id'];

      final response = await http
          .put(
            Uri.parse('$baseUrl/auteurs/$serverId'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'nom': auteur['nom'],
              'prenom': auteur['prenom'],
              'mail': auteur['mail'],
            }),
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final db = await DatabaseHelper.database;
        await db.update(
          'auteur',
          {'is_synced': 1},
          where: 'id = ?',
          whereArgs: [auteur['id']],
        );
        print('Auteur mis à jour: ${auteur['nom']}');
      } else if (response.statusCode == 404) {
        print('Auteur $serverId introuvable, recréation...');
        final db = await DatabaseHelper.database;
        await db.update(
          'auteur',
          {'server_id': null},
          where: 'id = ?',
          whereArgs: [auteur['id']],
        );
        await _createAuteur(auteur);
      } else {
        print('Erreur UPDATE auteur ${auteur['id']}');
      }
    } catch (e) {
      print('Exception UPDATE auteur: $e');
    }
  }

  Future<void> _createLivre(Map<String, dynamic> livre) async {
    try {
      // find server_id of FKs
      final db = await DatabaseHelper.database;

      final categorieLocal = await db.query(
        'categorie',
        where: 'id = ?',
        whereArgs: [livre['categorie_id']],
      );
      final auteurLocal = await db.query(
        'auteur',
        where: 'id = ?',
        whereArgs: [livre['auteur_id']],
      );

      if (categorieLocal.isEmpty || auteurLocal.isEmpty) {
        print('Livre ${livre['libelle']}: catégorie ou auteur non trouvé');
        return;
      }

      final categorieServerId = categorieLocal.first['server_id'];
      final auteurServerId = auteurLocal.first['server_id'];

      if (categorieServerId == null || auteurServerId == null) {
        print(
          'Livre ${livre['libelle']}: catégorie ou auteur pas encore synchronisé',
        );
        return;
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl/livres'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'libelle': livre['libelle'],
              'description': livre['description'],
              'categorieId': categorieServerId,
              'auteurId': auteurServerId,
            }),
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final serverData = json.decode(response.body);
        final serverId = serverData['id'];
        await DatabaseHelper.markLivreAsSynced(livre['id'], serverId);
        print('Livre créé: ${livre['libelle']}');
      } else {
        print('Erreur CREATE livre: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception CREATE livre: $e');
    }
  }

  Future<void> _updateLivre(Map<String, dynamic> livre) async {
    try {
      final serverId = livre['server_id'];

      final db = await DatabaseHelper.database;

      final categorieLocal = await db.query(
        'categorie',
        where: 'id = ?',
        whereArgs: [livre['categorie_id']],
      );
      final auteurLocal = await db.query(
        'auteur',
        where: 'id = ?',
        whereArgs: [livre['auteur_id']],
      );

      if (categorieLocal.isEmpty || auteurLocal.isEmpty) {
        print('Livre ${livre['libelle']}: FK invalides');
        return;
      }

      final categorieServerId = categorieLocal.first['server_id'];
      final auteurServerId = auteurLocal.first['server_id'];

      if (categorieServerId == null || auteurServerId == null) {
        print('Livre ${livre['libelle']}: FK pas synchronisées');
        return;
      }

      final response = await http
          .put(
            Uri.parse('$baseUrl/livres/${livre['id']}'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'libelle': livre['libelle'],
              'description': livre['description'],
              'categorieId': categorieServerId,
              'auteurId': auteurServerId,
            }),
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        await db.update(
          'livre',
          {'is_synced': 1},
          where: 'id = ?',
          whereArgs: [livre['id']],
        );
        print('Livre mis à jour: ${livre['libelle']}');
      } else if (response.statusCode == 404) {
        print('Livre $serverId introuvable, recréation...');
        await db.update(
          'livre',
          {'server_id': null},
          where: 'id = ?',
          whereArgs: [livre['id']],
        );
        await _createLivre(livre);
      } else {
        print('Error UPDATE livre ${livre['id']}');
      }
    } catch (e) {
      print('Exception UPDATE livre: $e');
    }
  }
}
