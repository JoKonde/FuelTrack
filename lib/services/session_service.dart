import 'package:shared_preferences/shared_preferences.dart';
import '../models/utilisateur.dart';
import '../repositories/utilisateur_repository.dart';

/// Gère la session locale (qui est connecté).
class SessionService {
  SessionService._();
  static final SessionService instance = SessionService._();

  static const _keyUserId = 'session_user_id';

  Utilisateur? _courant;

  Utilisateur? get utilisateur => _courant;
  bool get estConnecte => _courant != null;

  /// Restaure la session au démarrage de l'app (si un id est mémorisé).
  Future<Utilisateur?> restaurer() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_keyUserId);
    if (id == null) return null;
    _courant = await UtilisateurRepository.instance.trouverParId(id);
    if (_courant == null) {
      await prefs.remove(_keyUserId);
    }
    return _courant;
  }

  Future<void> connecter(Utilisateur user) async {
    _courant = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, user.id!);
  }

  Future<void> deconnecter() async {
    _courant = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
  }
}
