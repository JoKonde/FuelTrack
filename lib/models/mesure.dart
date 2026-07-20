/// Une jauge enregistrée : hauteur mesurée + volumes calculés.
class Mesure {
  final int? id;
  final int idCuve;
  final int idUtilisateur;
  /// Hauteur de carburant mesurée à la jauge (cm).
  final double hauteurMesureeCm;
  /// Température du produit (°C).
  final double temperatureC;
  /// Densité mesurée (ex. 0.84).
  final double densite;
  /// Volume géométrique brut (L) avant corrections.
  final double volumeBrutL;
  /// Volume après correction T° puis densité (L).
  final double volumeCorrigeL;
  /// Capacité encore disponible dans la cuve (L).
  final double volumeDisponibleL;
  final String dateMesure;

  const Mesure({
    this.id,
    required this.idCuve,
    required this.idUtilisateur,
    required this.hauteurMesureeCm,
    required this.temperatureC,
    required this.densite,
    required this.volumeBrutL,
    required this.volumeCorrigeL,
    required this.volumeDisponibleL,
    required this.dateMesure,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_cuve': idCuve,
      'id_utilisateur': idUtilisateur,
      'hauteur_mesuree_cm': hauteurMesureeCm,
      'temperature_c': temperatureC,
      'densite': densite,
      'volume_brut_l': volumeBrutL,
      'volume_corrige_l': volumeCorrigeL,
      'volume_disponible_l': volumeDisponibleL,
      'date_mesure': dateMesure,
    };
  }

  factory Mesure.fromMap(Map<String, dynamic> map) {
    return Mesure(
      id: map['id'] as int?,
      idCuve: map['id_cuve'] as int,
      idUtilisateur: map['id_utilisateur'] as int,
      hauteurMesureeCm: (map['hauteur_mesuree_cm'] as num).toDouble(),
      temperatureC: (map['temperature_c'] as num).toDouble(),
      densite: (map['densite'] as num).toDouble(),
      volumeBrutL: (map['volume_brut_l'] as num).toDouble(),
      volumeCorrigeL: (map['volume_corrige_l'] as num).toDouble(),
      volumeDisponibleL: (map['volume_disponible_l'] as num).toDouble(),
      dateMesure: map['date_mesure'] as String,
    );
  }
}
