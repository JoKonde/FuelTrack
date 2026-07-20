import '../database/app_database.dart';
import '../models/cuve.dart';

class CuveRepository {
  CuveRepository._();
  static final CuveRepository instance = CuveRepository._();

  Future<List<Cuve>> lister() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('cuves', orderBy: 'nom ASC');
    return rows.map(Cuve.fromMap).toList();
  }

  Future<Cuve?> trouverParId(int id) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('cuves', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Cuve.fromMap(rows.first);
  }

  Future<int> inserer(Cuve cuve) async {
    final db = await AppDatabase.instance.database;
    final map = cuve.toMap()..remove('id');
    return db.insert('cuves', map);
  }

  Future<int> modifier(Cuve cuve) async {
    final db = await AppDatabase.instance.database;
    return db.update(
      'cuves',
      cuve.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [cuve.id],
    );
  }

  Future<int> supprimer(int id) async {
    final db = await AppDatabase.instance.database;
    return db.delete('cuves', where: 'id = ?', whereArgs: [id]);
  }
}
