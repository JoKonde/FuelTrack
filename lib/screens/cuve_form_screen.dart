import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cuve.dart';
import '../repositories/cuve_repository.dart';
import '../theme/app_colors.dart';
import '../utils/volume_calculator.dart';
import '../widgets/common_widgets.dart';

/// Formulaire ajout / modification d'une cuve (dimensions en cm).
class CuveFormScreen extends StatefulWidget {
  final Cuve? cuve;

  const CuveFormScreen({super.key, this.cuve});

  @override
  State<CuveFormScreen> createState() => _CuveFormScreenState();
}

class _CuveFormScreenState extends State<CuveFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numeroCtrl = TextEditingController();
  final _nomCtrl = TextEditingController();
  final _hauteurCtrl = TextEditingController();
  final _rayonCtrl = TextEditingController();
  final _longueurCtrl = TextEditingController();
  final _largeurCtrl = TextEditingController();

  TypeCuve _type = TypeCuve.cylindriqueVerticale;
  bool _loading = false;
  String? _erreur;

  bool get _edition => widget.cuve != null;

  @override
  void initState() {
    super.initState();
    final c = widget.cuve;
    if (c != null) {
      _numeroCtrl.text = c.numeroUnique;
      _nomCtrl.text = c.nom;
      _type = c.type;
      _hauteurCtrl.text = c.hauteurCm.toString();
      _rayonCtrl.text = c.rayonCm.toString();
      _longueurCtrl.text = c.longueurCm.toString();
      _largeurCtrl.text = c.largeurCm.toString();
    }
  }

  @override
  void dispose() {
    _numeroCtrl.dispose();
    _nomCtrl.dispose();
    _hauteurCtrl.dispose();
    _rayonCtrl.dispose();
    _longueurCtrl.dispose();
    _largeurCtrl.dispose();
    super.dispose();
  }

  double? _parse(String text) => double.tryParse(text.replaceAll(',', '.'));

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _erreur = null;
    });

    try {
      final rayon = _parse(_rayonCtrl.text) ?? 0;
      final longueur = _parse(_longueurCtrl.text) ?? 0;
      final largeur = _parse(_largeurCtrl.text) ?? 0;
      // Cylindre horizontal : hauteur informative = diamètre (2 × rayon).
      final hauteur = _type == TypeCuve.cylindriqueHorizontale
          ? rayon * 2
          : (_parse(_hauteurCtrl.text) ?? 0);

      // Prépare une cuve temporaire pour calculer la capacité totale.
      final brouillon = Cuve(
        id: widget.cuve?.id,
        numeroUnique: _numeroCtrl.text.trim(),
        nom: _nomCtrl.text.trim(),
        type: _type,
        hauteurCm: hauteur,
        rayonCm: rayon,
        longueurCm: longueur,
        largeurCm: largeur,
        capaciteTotaleL: 0,
      );
      final capacite = VolumeCalculator.capaciteTotale(brouillon);
      final cuve = brouillon.copyWith(capaciteTotaleL: capacite);

      if (_edition) {
        await CuveRepository.instance.modifier(cuve);
      } else {
        await CuveRepository.instance.inserer(cuve);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _erreur = 'Impossible d\'enregistrer (numéro déjà utilisé ?).');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _requisPositif(String? v, {bool requis = true}) {
    if (!requis) return null;
    if (v == null || v.trim().isEmpty) return 'Requis';
    final n = _parse(v);
    if (n == null || n <= 0) return 'Valeur > 0';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final besoinRayon = _type == TypeCuve.cylindriqueVerticale ||
        _type == TypeCuve.cylindriqueHorizontale;
    final besoinLongueur = _type == TypeCuve.cylindriqueHorizontale ||
        _type == TypeCuve.rectangulaire;
    final besoinLargeur = _type == TypeCuve.rectangulaire;
    final besoinHauteur =
        _type == TypeCuve.cylindriqueVerticale || _type == TypeCuve.rectangulaire;

    return Scaffold(
      appBar: AppBar(title: Text(_edition ? 'Modifier la cuve' : 'Nouvelle cuve')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _numeroCtrl,
                decoration: const InputDecoration(
                  labelText: 'Numéro unique',
                  hintText: 'ex. CUVE-001',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Numéro requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(labelText: 'Nom de la cuve'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TypeCuve>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Type de cuve'),
                items: TypeCuve.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (t) {
                  if (t != null) setState(() => _type = t);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Dimensions (cm)',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              if (besoinHauteur) ...[
                TextFormField(
                  controller: _hauteurCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Hauteur (cm)'),
                  validator: _requisPositif,
                ),
                const SizedBox(height: 12),
              ],
              if (besoinRayon) ...[
                TextFormField(
                  controller: _rayonCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Rayon (cm)'),
                  validator: (v) => _requisPositif(v, requis: besoinRayon),
                ),
                const SizedBox(height: 12),
              ],
              if (besoinLongueur) ...[
                TextFormField(
                  controller: _longueurCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Longueur (cm)'),
                  validator: (v) => _requisPositif(v, requis: besoinLongueur),
                ),
                const SizedBox(height: 12),
              ],
              if (besoinLargeur) ...[
                TextFormField(
                  controller: _largeurCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Largeur (cm)'),
                  validator: (v) => _requisPositif(v, requis: besoinLargeur),
                ),
                const SizedBox(height: 12),
              ],
              // Pour cylindre horizontal : la hauteur cuve n'est pas utilisée
              // (diamètre = 2r). On stocke quand même 2r comme hauteur informative.
              if (_type == TypeCuve.cylindriqueHorizontale)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Astuce : pour une cuve horizontale, le diamètre = 2 × rayon.',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              if (_erreur != null)
                Text(_erreur!, style: GoogleFonts.manrope(color: AppColors.warning)),
              const SizedBox(height: 16),
              PrimaryButton(
                label: _edition ? 'Enregistrer' : 'Ajouter la cuve',
                loading: _loading,
                onPressed: _enregistrer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
