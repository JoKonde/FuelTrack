import 'package:flutter/material.dart';
import 'database/app_database.dart';
import 'services/session_service.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/accueil_screen.dart';

/// Point d'entrée FuelTrack.
///
/// Au démarrage :
/// 1) on ouvre SQLite (crée les tables + compte défaut si besoin),
/// 2) on restaure la session si l'utilisateur était déjà connecté.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Force l'ouverture DB (seed du compte fuel@gmail.com).
  await AppDatabase.instance.database;
  final user = await SessionService.instance.restaurer();
  runApp(FuelTrackApp(dejaConnecte: user != null));
}

class FuelTrackApp extends StatelessWidget {
  final bool dejaConnecte;

  const FuelTrackApp({super.key, required this.dejaConnecte});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FuelTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: dejaConnecte ? const AccueilScreen() : const LoginScreen(),
    );
  }
}
