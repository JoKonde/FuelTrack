import '../database/app_database.dart';
import '../models/mouvement.dart';

class MouvementRepository {
  MouvementRepository._();
  static final MouvementRepository instance = MouvementRepository._();

  Future<int> inserer(Mouvement m) async {
    final db = await AppDatabase.instance.database;
    return db.insert('mouvements', m.toMap()..remove('id'));
  }

  Future<List<Mouvement>> listerParCuve(int idCuve) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'mouvements',
      where: 'id_cuve = ?',
      whereArgs: [idCuve],
      orderBy: 'date_mouvement DESC',
    );
    return rows.map(Mouvement.fromMap).toList();
  }

  Future<List<Mouvement>> listerTous() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('mouvements', orderBy: 'date_mouvement DESC');
    return rows.map(Mouvement.fromMap).toList();
  }

  /// Stock théorique = somme(entrées) − somme(sorties) en litres.
  Future<double> stockTheorique(int idCuve) async {
    final mouvements = await listerParCuve(idCuve);
    double stock = 0;
    for (final m in mouvements) {
      if (m.type == TypeMouvement.entree) {
        stock += m.quantiteL;
      } else {
        stock -= m.quantiteL;
      }
    }
    return stock;
  }
}
