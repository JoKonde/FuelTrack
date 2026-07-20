/// Type d'un mouvement de stock (théorique).
enum TypeMouvement { entree, sortie }

extension TypeMouvementLabel on TypeMouvement {
  String get label => this == TypeMouvement.entree ? 'Entrée' : 'Sortie';
  String get dbValue => name;

  static TypeMouvement fromDb(String value) {
    return value == 'sortie' ? TypeMouvement.sortie : TypeMouvement.entree;
  }
}

/// Entrée ou sortie de carburant → alimente le stock théorique.
class Mouvement {
  final int? id;
  final int idCuve;
  final int idUtilisateur;
  final TypeMouvement type;
  /// Quantité en litres.
  final double quantiteL;
  final String motif;
  final String dateMouvement;

  const Mouvement({
    this.id,
    required this.idCuve,
    required this.idUtilisateur,
    required this.type,
    required this.quantiteL,
    required this.motif,
    required this.dateMouvement,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_cuve': idCuve,
      'id_utilisateur': idUtilisateur,
      'type_mouvement': type.dbValue,
      'quantite_l': quantiteL,
      'motif': motif,
      'date_mouvement': dateMouvement,
    };
  }

  factory Mouvement.fromMap(Map<String, dynamic> map) {
    return Mouvement(
      id: map['id'] as int?,
      idCuve: map['id_cuve'] as int,
      idUtilisateur: map['id_utilisateur'] as int,
      type: TypeMouvementLabel.fromDb(map['type_mouvement'] as String),
      quantiteL: (map['quantite_l'] as num).toDouble(),
      motif: map['motif'] as String? ?? '',
      dateMouvement: map['date_mouvement'] as String,
    );
  }
}
