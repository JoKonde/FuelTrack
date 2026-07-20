import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/cuve.dart';
import '../models/mouvement.dart';
import '../repositories/cuve_repository.dart';
import '../repositories/mouvement_repository.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';

/// Entrées / sorties → stock théorique par cuve.
class MouvementsScreen extends StatefulWidget {
  const MouvementsScreen({super.key});

  @override
  State<MouvementsScreen> createState() => _MouvementsScreenState();
}

class _MouvementsScreenState extends State<MouvementsScreen> {
  List<Cuve> _cuves = [];
  Cuve? _selection;
  List<Mouvement> _mouvements = [];
  double _stockTheorique = 0;
  bool _loading = true;

  final _qteCtrl = TextEditingController();
  final _motifCtrl = TextEditingController();
  TypeMouvement _type = TypeMouvement.entree;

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
    if (_selection != null) await _chargerMouvements();
  }

  Future<void> _chargerMouvements() async {
    if (_selection?.id == null) return;
    final list = await MouvementRepository.instance.listerParCuve(_selection!.id!);
    final stock =
        await MouvementRepository.instance.stockTheorique(_selection!.id!);
    if (!mounted) return;
    setState(() {
      _mouvements = list;
      _stockTheorique = stock;
    });
  }

  @override
  void dispose() {
    _qteCtrl.dispose();
    _motifCtrl.dispose();
    super.dispose();
  }

  Future<void> _ajouter() async {
    final user = SessionService.instance.utilisateur;
    if (_selection?.id == null || user?.id == null) return;
    final qte = double.tryParse(_qteCtrl.text.replaceAll(',', '.'));
    if (qte == null || qte <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantité invalide (litres).')),
      );
      return;
    }

    await MouvementRepository.instance.inserer(
      Mouvement(
        idCuve: _selection!.id!,
        idUtilisateur: user!.id!,
        type: _type,
        quantiteL: qte,
        motif: _motifCtrl.text.trim(),
        dateMouvement: DateTime.now().toIso8601String(),
      ),
    );
    _qteCtrl.clear();
    _motifCtrl.clear();
    await _chargerMouvements();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mouvement enregistré.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Mouvements de stock')),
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
                        await _chargerMouvements();
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stock théorique',
                            style: GoogleFonts.manrope(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${_stockTheorique.toStringAsFixed(1)} L',
                            style: GoogleFonts.manrope(
                              color: AppColors.accent,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Nouveau mouvement',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<TypeMouvement>(
                      segments: const [
                        ButtonSegment(
                          value: TypeMouvement.entree,
                          label: Text('Entrée'),
                          icon: Icon(Icons.add),
                        ),
                        ButtonSegment(
                          value: TypeMouvement.sortie,
                          label: Text('Sortie'),
                          icon: Icon(Icons.remove),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (s) => setState(() => _type = s.first),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _qteCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Quantité (L)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _motifCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Motif (optionnel)',
                      ),
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(label: 'Enregistrer', onPressed: _ajouter),
                    const SizedBox(height: 24),
                    Text(
                      'Historique des mouvements',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_mouvements.isEmpty)
                      Text(
                        'Aucun mouvement pour cette cuve.',
                        style: GoogleFonts.manrope(color: AppColors.textSecondary),
                      )
                    else
                      ..._mouvements.map((m) {
                        final date = DateTime.tryParse(m.dateMouvement);
                        final isEntree = m.type == TypeMouvement.entree;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            isEntree ? Icons.arrow_downward : Icons.arrow_upward,
                            color: isEntree ? AppColors.success : AppColors.warning,
                          ),
                          title: Text(
                            '${m.type.label} · ${m.quantiteL.toStringAsFixed(1)} L',
                            style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            [
                              if (m.motif.isNotEmpty) m.motif,
                              if (date != null) fmt.format(date),
                            ].join(' · '),
                          ),
                        );
                      }),
                  ],
                ),
    );
  }
}
