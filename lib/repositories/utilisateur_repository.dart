import '../database/app_database.dart';
import '../models/utilisateur.dart';
import '../utils/password_helper.dart';

class UtilisateurRepository {
  UtilisateurRepository._();
  static final UtilisateurRepository instance = UtilisateurRepository._();

  Future<Utilisateur?> trouverParId(int id) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query('utilisateurs', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Utilisateur.fromMap(rows.first);
  }

  Future<Utilisateur?> trouverParEmail(String email) async {
    final db = await AppDatabase.instance.database;
    final rows = await db.query(
      'utilisateurs',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (rows.isEmpty) return null;
    return Utilisateur.fromMap(rows.first);
  }

  /// Connexion : email + mot de passe → utilisateur ou null.
  Future<Utilisateur?> authentifier(String email, String motDePasse) async {
    final user = await trouverParEmail(email);
    if (user == null) return null;
    if (!PasswordHelper.verifier(motDePasse, user.motDePasseHash)) return null;
    return user;
  }

  /// Inscription : email, nom, prénom, mot de passe.
  Future<Utilisateur> creer({
    required String email,
    required String nom,
    required String prenom,
    required String motDePasse,
  }) async {
    final db = await AppDatabase.instance.database;
    final emailNorm = email.trim().toLowerCase();
    final existant = await trouverParEmail(emailNorm);
    if (existant != null) {
      throw Exception('Cet email est déjà utilisé.');
    }
    final user = Utilisateur(
      email: emailNorm,
      nom: nom.trim(),
      prenom: prenom.trim(),
      motDePasseHash: PasswordHelper.hash(motDePasse),
      dateCreation: DateTime.now().toIso8601String(),
    );
    final id = await db.insert('utilisateurs', user.toMap()..remove('id'));
    return user.copyWithId(id);
  }
}

extension on Utilisateur {
  Utilisateur copyWithId(int id) => Utilisateur(
        id: id,
        email: email,
        nom: nom,
        prenom: prenom,
        motDePasseHash: motDePasseHash,
        dateCreation: dateCreation,
      );
}
