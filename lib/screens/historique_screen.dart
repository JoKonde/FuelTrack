import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/cuve.dart';
import '../models/mesure.dart';
import '../repositories/cuve_repository.dart';
import '../repositories/mesure_repository.dart';
import '../theme/app_colors.dart';

/// Historique de toutes les mesures / calculs enregistrés.
class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key});

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  List<Mesure> _mesures = [];
  Map<int, Cuve> _cuvesParId = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _loading = true);
    final mesures = await MesureRepository.instance.listerToutes();
    final cuves = await CuveRepository.instance.lister();
    final map = {for (final c in cuves) if (c.id != null) c.id!: c};
    if (!mounted) return;
    setState(() {
      _mesures = mesures;
      _cuvesParId = map;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _mesures.isEmpty
              ? Center(
                  child: Text(
                    'Aucune mesure enregistrée.',
                    style: GoogleFonts.manrope(color: AppColors.textSecondary),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _charger,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _mesures.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final m = _mesures[index];
                      final cuve = _cuvesParId[m.idCuve];
                      final date = DateTime.tryParse(m.dateMesure);
                      return Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          title: Text(
                            cuve?.nom ?? 'Cuve #${m.idCuve}',
                            style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            'H=${m.hauteurMesureeCm.toStringAsFixed(1)} cm · '
                            'T=${m.temperatureC.toStringAsFixed(1)}°C · '
                            'd=${m.densite.toStringAsFixed(3)}\n'
                            'Corrigé : ${m.volumeCorrigeL.toStringAsFixed(1)} L'
                            '${date != null ? ' · ${fmt.format(date)}' : ''}',
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
