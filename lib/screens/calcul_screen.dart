import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cuve.dart';
import '../models/mesure.dart';
import '../repositories/cuve_repository.dart';
import '../repositories/mesure_repository.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../utils/volume_calculator.dart';
import '../widgets/common_widgets.dart';

/// Écran central : hauteur mesurée + T° + densité → litrage.
class CalculScreen extends StatefulWidget {
  const CalculScreen({super.key});

  @override
  State<CalculScreen> createState() => _CalculScreenState();
}

class _CalculScreenState extends State<CalculScreen> {
  final _formKey = GlobalKey<FormState>();
  final _hauteurCtrl = TextEditingController();
  final _tempCtrl = TextEditingController(text: '15');
  final _densiteCtrl = TextEditingController(text: '0.84');

  List<Cuve> _cuves = [];
  Cuve? _selection;
  ResultatCalcul? _resultat;
  bool _loading = true;
  bool _calculating = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final list = await CuveRepository.instance.lister();
    if (!mounted) return;
    setState(() {
      _cuves = list;
      _selection = list.isNotEmpty ? list.first : null;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _hauteurCtrl.dispose();
    _tempCtrl.dispose();
    _densiteCtrl.dispose();
    super.dispose();
  }

  double? _parse(String t) => double.tryParse(t.replaceAll(',', '.'));

  Future<void> _calculer({required bool enregistrer}) async {
    if (!_formKey.currentState!.validate() || _selection == null) return;
    final user = SessionService.instance.utilisateur;
    if (user?.id == null) return;

    setState(() => _calculating = true);
    try {
      final hauteur = _parse(_hauteurCtrl.text)!;
      final temp = _parse(_tempCtrl.text) ?? 15;
      final densite = _parse(_densiteCtrl.text) ?? 0.84;

      final res = VolumeCalculator.calculer(
        cuve: _selection!,
        hauteurMesureeCm: hauteur,
        temperatureC: temp,
        densite: densite,
      );

      setState(() => _resultat = res);

      if (enregistrer) {
        // Pour cylindre horizontal, on mémorise aussi 2r comme hauteur cuve si 0.
        await MesureRepository.instance.inserer(
          Mesure(
            idCuve: _selection!.id!,
            idUtilisateur: user!.id!,
            hauteurMesureeCm: hauteur,
            temperatureC: temp,
            densite: densite,
            volumeBrutL: res.volumeBrutL,
            volumeCorrigeL: res.volumeCorrigeL,
            volumeDisponibleL: res.volumeDisponibleL,
            dateMesure: DateTime.now().toIso8601String(),
          ),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mesure enregistrée dans l\'historique.')),
        );
      }
    } finally {
      if (mounted) setState(() => _calculating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calcul volumétrique')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _cuves.isEmpty
              ? Center(
                  child: Text(
                    'Ajoutez d\'abord une cuve.',
                    style: GoogleFonts.manrope(color: AppColors.textSecondary),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<Cuve>(
                          value: _selection,
                          decoration: const InputDecoration(labelText: 'Cuve'),
                          items: _cuves
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text('${c.nom} (${c.numeroUnique})'),
                                ),
                              )
                              .toList(),
                          onChanged: (c) => setState(() {
                            _selection = c;
                            _resultat = null;
                          }),
                        ),
                        if (_selection != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${_selection!.type.label} · Capacité '
                            '${_selection!.capaciteTotaleL.toStringAsFixed(1)} L',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _hauteurCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Hauteur mesurée (cm)',
                            hintText: 'ex. 150',
                          ),
                          validator: (v) {
                            final n = _parse(v ?? '');
                            if (n == null || n < 0) return 'Hauteur invalide';
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _tempCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Température (°C)',
                            hintText: 'réf. 15',
                          ),
                          validator: (v) =>
                              _parse(v ?? '') == null ? 'Température invalide' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _densiteCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Densité',
                            hintText: 'ex. 0.84',
                          ),
                          validator: (v) {
                            final n = _parse(v ?? '');
                            if (n == null || n <= 0) return 'Densité invalide';
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Calculer',
                          loading: _calculating,
                          onPressed: () => _calculer(enregistrer: false),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: _calculating
                              ? null
                              : () => _calculer(enregistrer: true),
                          child: const Text('Calculer et enregistrer'),
                        ),
                        if (_resultat != null) ...[
                          const SizedBox(height: 28),
                          const Divider(),
                          const SizedBox(height: 12),
                          Text(
                            'Résultats',
                            style: GoogleFonts.manrope(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          VolumeHero(
                            label: 'Volume brut',
                            litres: _resultat!.volumeBrutL,
                          ),
                          const SizedBox(height: 14),
                          VolumeHero(
                            label: 'Volume corrigé (T° + densité)',
                            litres: _resultat!.volumeCorrigeL,
                            color: AppColors.success,
                          ),
                          const SizedBox(height: 14),
                          VolumeHero(
                            label: 'Volume disponible',
                            litres: _resultat!.volumeDisponibleL,
                            color: AppColors.accent,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }
}
