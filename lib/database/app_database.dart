import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../utils/password_helper.dart';

/// Point d'accès unique à la base SQLite locale `fueltrack.db`.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'fueltrack.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _ouvrir();
    return _db!;
  }

  Future<Database> _ouvrir() async {
    final chemin = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      chemin,
      version: _dbVersion,
      onConfigure: (db) async {
        // Active les clés étrangères (CASCADE delete mesures/mouvements).
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  /// Création des tables + compte par défaut au premier lancement.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        mot_de_passe_hash TEXT NOT NULL,
        date_creation TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cuves (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        numero_unique TEXT NOT NULL UNIQUE,
        nom TEXT NOT NULL,
        type_cuve TEXT NOT NULL,
        hauteur_cm REAL NOT NULL,
        rayon_cm REAL NOT NULL DEFAULT 0,
        longueur_cm REAL NOT NULL DEFAULT 0,
        largeur_cm REAL NOT NULL DEFAULT 0,
        capacite_totale_l REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE mesures (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_cuve INTEGER NOT NULL,
        id_utilisateur INTEGER NOT NULL,
        hauteur_mesuree_cm REAL NOT NULL,
        temperature_c REAL NOT NULL,
        densite REAL NOT NULL,
        volume_brut_l REAL NOT NULL,
        volume_corrige_l REAL NOT NULL,
        volume_disponible_l REAL NOT NULL,
        date_mesure TEXT NOT NULL,
        FOREIGN KEY (id_cuve) REFERENCES cuves (id) ON DELETE CASCADE,
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateurs (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE mouvements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_cuve INTEGER NOT NULL,
        id_utilisateur INTEGER NOT NULL,
        type_mouvement TEXT NOT NULL,
        quantite_l REAL NOT NULL,
        motif TEXT NOT NULL DEFAULT '',
        date_mouvement TEXT NOT NULL,
        FOREIGN KEY (id_cuve) REFERENCES cuves (id) ON DELETE CASCADE,
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateurs (id)
      )
    ''');

    // Compte seed demandé : fuel@gmail.com / 123456789
    await db.insert('utilisateurs', {
      'email': 'fuel@gmail.com',
      'nom': 'Fuel',
      'prenom': 'Admin',
      'mot_de_passe_hash': PasswordHelper.hash('123456789'),
      'date_creation': DateTime.now().toIso8601String(),
    });
  }
}
