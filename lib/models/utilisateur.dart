/// Compte utilisateur local (SQLite).
class Utilisateur {
  final int? id;
  final String email;
  final String nom;
  final String prenom;
  /// Mot de passe hashé (SHA-256), jamais en clair.
  final String motDePasseHash;
  final String dateCreation;

  const Utilisateur({
    this.id,
    required this.email,
    required this.nom,
    required this.prenom,
    required this.motDePasseHash,
    required this.dateCreation,
  });

  String get nomComplet => '$prenom $nom';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'nom': nom,
      'prenom': prenom,
      'mot_de_passe_hash': motDePasseHash,
      'date_creation': dateCreation,
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      id: map['id'] as int?,
      email: map['email'] as String,
      nom: map['nom'] as String,
      prenom: map['prenom'] as String,
      motDePasseHash: map['mot_de_passe_hash'] as String,
      dateCreation: map['date_creation'] as String,
    );
  }
}
