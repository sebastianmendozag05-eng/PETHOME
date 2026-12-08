import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../data/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo);
  final AuthRepository _repo;

  bool isLoading = false;
  String? error;

  Stream<User?> get authChanges => _repo.authChanges;
  User? get user => _repo.currentUser;

  Future<bool> login(String email, String password) =>
      _run(() => _repo.login(email.trim(), password));

  Future<bool> register(
    String email,
    String password,
    Map<String, dynamic> perfil,
  ) => _run(() => _repo.register(email.trim(), password, perfil));

  Future<void> logout() => _repo.logout();

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = _message(e.code);
      return false;
    } catch (_) {
      error = 'Ocurrió un error inesperado. Intenta de nuevo.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _message(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Ese correo ya está registrado.';
      case 'invalid-email':
        return 'El correo no es válido.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'network-request-failed':
        return 'Sin conexión a internet.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento.';
      default:
        return 'No se pudo completar la acción ($code).';
    }
  }
}