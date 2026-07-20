import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/session_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';
import 'login_screen.dart';
import 'cuves_list_screen.dart';
import 'calcul_screen.dart';
import 'mouvements_screen.dart';
import 'comparaison_screen.dart';
import 'historique_screen.dart';

/// Accueil — raccourcis vers les modules MVP.
class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  Future<void> _deconnecter(BuildContext context) async {
    await SessionService.instance.deconnecter();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = SessionService.instance.utilisateur;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FuelTrack'),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout),
            onPressed: () => _deconnecter(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            user != null ? 'Bonjour, ${user.prenom}' : 'Bonjour',
            style: GoogleFonts.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Gestion volumétrique — cm / L',
            style: GoogleFonts.manrope(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          HomeTile(
            icon: Icons.propane_tank_outlined,
            title: 'Cuves',
            subtitle: 'Ajouter et gérer les réservoirs',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CuvesListScreen()),
            ),
          ),
          const SizedBox(height: 12),
          HomeTile(
            icon: Icons.calculate_outlined,
            title: 'Calcul volumétrique',
            subtitle: 'Hauteur → litres (T° / densité)',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CalculScreen()),
            ),
          ),
          const SizedBox(height: 12),
          HomeTile(
            icon: Icons.swap_vert,
            title: 'Mouvements de stock',
            subtitle: 'Entrées / sorties → stock théorique',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MouvementsScreen()),
            ),
          ),
          const SizedBox(height: 12),
          HomeTile(
            icon: Icons.compare_arrows,
            title: 'Comparaison',
            subtitle: 'Stock théorique vs stock jaugé',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ComparaisonScreen()),
            ),
          ),
          const SizedBox(height: 12),
          HomeTile(
            icon: Icons.history,
            title: 'Historique',
            subtitle: 'Mesures et calculs enregistrés',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoriqueScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
