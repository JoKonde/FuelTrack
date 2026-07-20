import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/cuve.dart';
import '../repositories/cuve_repository.dart';
import '../theme/app_colors.dart';
import 'cuve_form_screen.dart';

/// Liste des cuves enregistrées.
class CuvesListScreen extends StatefulWidget {
  const CuvesListScreen({super.key});

  @override
  State<CuvesListScreen> createState() => _CuvesListScreenState();
}

class _CuvesListScreenState extends State<CuvesListScreen> {
  List<Cuve> _cuves = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _loading = true);
    final list = await CuveRepository.instance.lister();
    if (!mounted) return;
    setState(() {
      _cuves = list;
      _loading = false;
    });
  }

  Future<void> _supprimer(Cuve cuve) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text('Supprimer la cuve « ${cuve.nom} » ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true && cuve.id != null) {
      await CuveRepository.instance.supprimer(cuve.id!);
      _charger();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cuves')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final changed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const CuveFormScreen()),
          );
          if (changed == true) _charger();
        },
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _cuves.isEmpty
              ? Center(
                  child: Text(
                    'Aucune cuve.\nAppuyez sur + pour en ajouter.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(color: AppColors.textSecondary),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _charger,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _cuves.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final c = _cuves[index];
                      return Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          title: Text(
                            c.nom,
                            style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${c.numeroUnique} · ${c.type.label}\n'
                            'Capacité : ${c.capaciteTotaleL.toStringAsFixed(1)} L',
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'edit') {
                                final changed = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CuveFormScreen(cuve: c),
                                  ),
                                );
                                if (changed == true) _charger();
                              } else if (v == 'delete') {
                                _supprimer(c);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Modifier')),
                              PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
