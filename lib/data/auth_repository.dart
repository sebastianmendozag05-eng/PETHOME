import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  /// Crea la cuenta y guarda el perfil en `usuarios/{uid}`.
  Future<void> register(
    String email,
    String password,
    Map<String, dynamic> perfil,
  ) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = cred.user;
    if (user == null) return;

    // El perfil es complementario: si falla, la cuenta ya quedó creada.
    try {
      final nombreCompleto =
          '${perfil['nombre']} ${perfil['apellidoPaterno']}'.trim();
      await user.updateDisplayName(nombreCompleto);
      await user.reload();
    } catch (_) {}
    try {
      await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).set({
        ...perfil,
        'email': email,
        'creadoEn': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> logout() => _auth.signOut();
}