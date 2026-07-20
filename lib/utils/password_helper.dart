import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Hash SHA-256 du mot de passe (stockage local, jamais en clair).
class PasswordHelper {
  PasswordHelper._();

  static String hash(String motDePasse) {
    final bytes = utf8.encode(motDePasse);
    return sha256.convert(bytes).toString();
  }

  static bool verifier(String motDePasse, String hashStocke) {
    return hash(motDePasse) == hashStocke;
  }
}
