import '../database/app_database.dart';
import '../models/mesure.dart';

class MesureRepository {
  MesureRepository._();
  static final MesureRepository instance = MesureRepository._();

  Future<int> inserer(Mesure mesure) async {
    final db = await AppDatabase.instance.database;
    return db.insert('mesures', mesure.toMap()..remove('id'));
  }

  Future<List<Mesure>> listerToutes() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('mesures', orderBy: 'date_mesure DESC');
    return rows.map(Mesure.fromMap).toList();
  }

  Future<List<Mesure>> listerParCuve(int idCuve) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'mesures',
      where: 'id_cuve = ?',
      whereArgs: [idCuve],
      orderBy: 'date_mesure DESC',
    );
    return rows.map(Mesure.fromMap).toList();
  }

  /// Dernière jauge connue pour une cuve (= stock jaugé actuel).
  Future<Mesure?> dernierePourCuve(int idCuve) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'mesures',
      where: 'id_cuve = ?',
      whereArgs: [idCuve],
      orderBy: 'date_mesure DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Mesure.fromMap(rows.first);
  }
}
