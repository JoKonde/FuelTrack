/// Types de cuves supportés (mémoire TFC — 3 formes géométriques).
enum TypeCuve {
  cylindriqueVerticale,
  cylindriqueHorizontale,
  rectangulaire,
}

extension TypeCuveLabel on TypeCuve {
  /// Libellé affiché dans l'UI.
  String get label {
    switch (this) {
      case TypeCuve.cylindriqueVerticale:
        return 'Cylindrique verticale';
      case TypeCuve.cylindriqueHorizontale:
        return 'Cylindrique horizontale';
      case TypeCuve.rectangulaire:
        return 'Rectangulaire';
    }
  }

  /// Valeur stockée en SQLite.
  String get dbValue => name;

  static TypeCuve fromDb(String value) {
    return TypeCuve.values.firstWhere(
      (t) => t.name == value,
      orElse: () => TypeCuve.cylindriqueVerticale,
    );
  }
}

/// Fiche technique d'une cuve. Dimensions en **cm**.
class Cuve {
  final int? id;
  final String numeroUnique;
  final String nom;
  final TypeCuve type;
  /// Hauteur intérieure de la cuve (cm).
  final double hauteurCm;
  /// Rayon (cm) — cylindres.
  final double rayonCm;
  /// Longueur (cm) — rectangulaire ou cylindre horizontal.
  final double longueurCm;
  /// Largeur (cm) — rectangulaire.
  final double largeurCm;
  /// Capacité totale calculée à la création (L).
  final double capaciteTotaleL;

  const Cuve({
    this.id,
    required this.numeroUnique,
    required this.nom,
    required this.type,
    required this.hauteurCm,
    this.rayonCm = 0,
    this.longueurCm = 0,
    this.largeurCm = 0,
    required this.capaciteTotaleL,
  });

  Cuve copyWith({
    int? id,
    String? numeroUnique,
    String? nom,
    TypeCuve? type,
    double? hauteurCm,
    double? rayonCm,
    double? longueurCm,
    double? largeurCm,
    double? capaciteTotaleL,
  }) {
    return Cuve(
      id: id ?? this.id,
      numeroUnique: numeroUnique ?? this.numeroUnique,
      nom: nom ?? this.nom,
      type: type ?? this.type,
      hauteurCm: hauteurCm ?? this.hauteurCm,
      rayonCm: rayonCm ?? this.rayonCm,
      longueurCm: longueurCm ?? this.longueurCm,
      largeurCm: largeurCm ?? this.largeurCm,
      capaciteTotaleL: capaciteTotaleL ?? this.capaciteTotaleL,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'numero_unique': numeroUnique,
      'nom': nom,
      'type_cuve': type.dbValue,
      'hauteur_cm': hauteurCm,
      'rayon_cm': rayonCm,
      'longueur_cm': longueurCm,
      'largeur_cm': largeurCm,
      'capacite_totale_l': capaciteTotaleL,
    };
  }

  factory Cuve.fromMap(Map<String, dynamic> map) {
    return Cuve(
      id: map['id'] as int?,
      numeroUnique: map['numero_unique'] as String,
      nom: map['nom'] as String,
      type: TypeCuveLabel.fromDb(map['type_cuve'] as String),
      hauteurCm: (map['hauteur_cm'] as num).toDouble(),
      rayonCm: (map['rayon_cm'] as num).toDouble(),
      longueurCm: (map['longueur_cm'] as num).toDouble(),
      largeurCm: (map['largeur_cm'] as num).toDouble(),
      capaciteTotaleL: (map['capacite_totale_l'] as num).toDouble(),
    );
  }
}
