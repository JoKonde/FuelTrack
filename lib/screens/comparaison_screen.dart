import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cuve.dart';
import '../repositories/cuve_repository.dart';
import '../repositories/mesure_repository.dart';
import '../repositories/mouvement_repository.dart';
import '../theme/app_colors.dart';

/// Compare stock théorique (mouvements) vs stock jaugé (dernière mesure).
class ComparaisonScreen extends StatefulWidget {
  const ComparaisonScreen({super.key});

  @override
  State<ComparaisonScreen> createState() => _ComparaisonScreenState();
}

class _ComparaisonScreenState extends State<ComparaisonScreen> {
  List<Cuve> _cuves = [];
  Cuve? _selection;
  double _theorique = 0;
  double? _jauge;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final cuves = await CuveRepository.instance.lister();
    if (!mounted) return;
    setState(() {
      _cuves = cuves;
      _selection = cuves.isNotEmpty ? cuves.first : null;
      _loading = false;
    });
    if (_selection != null) await _comparer();
  }

  Future<void> _comparer() async {
    if (_selection?.id == null) return;
    setState(() => _busy = true);
    final theo =
        await MouvementRepository.instance.stockTheorique(_selection!.id!);
    final mesure =
        await MesureRepository.instance.dernierePourCuve(_selection!.id!);
    if (!mounted) return;
    setState(() {
      _theorique = theo;
      _jauge = mesure?.volumeCorrigeL;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ecart = _jauge != null ? _theorique - _jauge! : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Comparaison')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _cuves.isEmpty
              ? Center(
                  child: Text(
                    'Ajoutez d\'abord une cuve.',
                    style: GoogleFonts.manrope(color: AppColors.textSecondary),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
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
                      onChanged: (c) async {
                        setState(() => _selection = c);
                        await _comparer();
                      },
                    ),
                    const SizedBox(height: 20),
                    if (_busy)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      Row(
                        children: [
                          Expanded(
                            child: _ColonneStock(
                              titre: 'Théorique',
                              sousTitre: 'Mouvements',
                              litres: _theorique,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ColonneStock(
                              titre: 'Jaugé',
                              sousTitre: 'Dernière mesure',
                              litres: _jauge,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Écart (théorique − jaugé)',
                              style: GoogleFonts.manrope(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ecart == null
                                  ? 'Pas encore de mesure jaugée'
                                  : '${ecart.toStringAsFixed(1)} L',
                              style: GoogleFonts.manrope(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: ecart == null
                                    ? AppColors.textSecondary
                                    : (ecart.abs() < 0.5
                                        ? AppColors.success
                                        : AppColors.warning),
                              ),
                            ),
                            if (ecart != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                ecart > 0.5
                                    ? 'Le stock théorique est supérieur au jaugé (perte possible).'
                                    : ecart < -0.5
                                        ? 'Le jaugé est supérieur au théorique (excédent / erreur saisie).'
                                        : 'Écart négligeable — stocks cohérents.',
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }
}

class _ColonneStock extends StatelessWidget {
  final String titre;
  final String sousTitre;
  final double? litres;
  final Color color;

  const _ColonneStock({
    required this.titre,
    required this.sousTitre,
    required this.litres,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            sousTitre,
            style: GoogleFonts.manrope(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            litres == null ? '—' : '${litres!.toStringAsFixed(1)} L',
            style: GoogleFonts.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
