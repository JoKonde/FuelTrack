import 'dart:math';
import '../models/cuve.dart';

/// Résultat d'un calcul volumétrique (unités : cm → L).
class ResultatCalcul {
  final double volumeBrutL;
  final double volumeCorrigeL;
  final double volumeDisponibleL;

  const ResultatCalcul({
    required this.volumeBrutL,
    required this.volumeCorrigeL,
    required this.volumeDisponibleL,
  });
}

/// Formules géométriques du mémoire TFC + corrections T° / densité.
///
/// Conversion : 1 cm³ = 0.001 L  →  volume_L = volume_cm3 / 1000.
class VolumeCalculator {
  VolumeCalculator._();

  /// Coefficient d'expansion volumique (approximation produits pétroliers).
  static const double coeffDilatation = 0.00065;

  /// Température de référence (°C) pour la correction.
  static const double temperatureReference = 15.0;

  /// Densité de référence par défaut (gasoil approx.).
  static const double densiteReference = 0.84;

  /// Volume total théorique de la cuve pleine (L).
  static double capaciteTotale(Cuve cuve) {
    switch (cuve.type) {
      case TypeCuve.cylindriqueVerticale:
        // V = π r² H  (cm³) → L
        return (pi * cuve.rayonCm * cuve.rayonCm * cuve.hauteurCm) / 1000.0;
      case TypeCuve.cylindriqueHorizontale:
        // Cylindre horizontal plein : π r² L
        return (pi * cuve.rayonCm * cuve.rayonCm * cuve.longueurCm) / 1000.0;
      case TypeCuve.rectangulaire:
        // V = L × l × H
        return (cuve.longueurCm * cuve.largeurCm * cuve.hauteurCm) / 1000.0;
    }
  }

  /// Volume contenu selon la hauteur de liquide mesurée (cm) → L brut.
  static double volumeBrut(Cuve cuve, double hauteurLiquideCm) {
    // Sécurité : hauteur mesurée ne peut pas dépasser la hauteur / diamètre utile.
    final h = hauteurLiquideCm.clamp(0.0, _hauteurMaxMesure(cuve));

    switch (cuve.type) {
      case TypeCuve.cylindriqueVerticale:
        // Proportionnel : π r² h
        return (pi * cuve.rayonCm * cuve.rayonCm * h) / 1000.0;

      case TypeCuve.rectangulaire:
        // L × l × h
        return (cuve.longueurCm * cuve.largeurCm * h) / 1000.0;

      case TypeCuve.cylindriqueHorizontale:
        // Volume partiel = aire du segment circulaire × longueur
        final r = cuve.rayonCm;
        if (r <= 0) return 0;
        // Formule segment : r² acos((r-h)/r) − (r-h) √(2rh − h²)
        final ratio = ((r - h) / r).clamp(-1.0, 1.0);
        final aire =
            r * r * acos(ratio) - (r - h) * sqrt(max(0.0, 2 * r * h - h * h));
        return (aire * cuve.longueurCm) / 1000.0;
    }
  }

  /// Hauteur max mesurable selon le type (cm).
  static double _hauteurMaxMesure(Cuve cuve) {
    switch (cuve.type) {
      case TypeCuve.cylindriqueVerticale:
      case TypeCuve.rectangulaire:
        return cuve.hauteurCm;
      case TypeCuve.cylindriqueHorizontale:
        // Diamètre = 2r
        return cuve.rayonCm * 2;
    }
  }

  /// Correction température (réf. 15°C) — formule du mémoire.
  static double corrigerTemperature(double volumeBrutL, double temperatureC) {
    final ecart = temperatureC - temperatureReference;
    return volumeBrutL * (1 - coeffDilatation * ecart);
  }

  /// Correction densité par rapport à une densité de référence.
  static double corrigerDensite(
    double volumeL, {
    required double densite,
    double densiteRef = densiteReference,
  }) {
    if (densiteRef == 0) return volumeL;
    return volumeL * (densite / densiteRef);
  }

  /// Pipeline complet : brut → T° → densité → disponible.
  static ResultatCalcul calculer({
    required Cuve cuve,
    required double hauteurMesureeCm,
    required double temperatureC,
    required double densite,
  }) {
    final brut = volumeBrut(cuve, hauteurMesureeCm);
    final apresTemp = corrigerTemperature(brut, temperatureC);
    final corrige = corrigerDensite(apresTemp, densite: densite);
    final capacite = capaciteTotale(cuve);
    final disponible = max(0.0, capacite - corrige);
    return ResultatCalcul(
      volumeBrutL: brut,
      volumeCorrigeL: corrige,
      volumeDisponibleL: disponible,
    );
  }
}
