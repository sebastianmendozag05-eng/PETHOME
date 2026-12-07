import 'package:cloud_firestore/cloud_firestore.dart';

/// Guarda los favoritos de cada usuario.
abstract class FavoritesRepository {
  /// Emite el conjunto de ids favoritos cada vez que cambia.
  Stream<Set<String>> observarFavoritos(String usuarioId);
  Future<void> agregar(String usuarioId, String animalId);
  Future<void> quitar(String usuarioId, String animalId);
}

/// Favoritos en Firestore: `usuarios/{uid}/favoritos/{animalId}`.
///
/// Cada documento guarda el id del animal y la fecha en que se marcó, así
/// los favoritos se conservan al cerrar la app o cambiar de dispositivo.
class FirestoreFavoritesRepository implements FavoritesRepository {
  final FirebaseFirestore? _dbInyectada;

  FirestoreFavoritesRepository({FirebaseFirestore? db}) : _dbInyectada = db;

  FirebaseFirestore get _db => _dbInyectada ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _coleccion(String usuarioId) =>
      _db.collection('usuarios').doc(usuarioId).collection('favoritos');

  @override
  Stream<Set<String>> observarFavoritos(String usuarioId) =>
      _coleccion(usuarioId)
          .snapshots()
          .map((s) => s.docs.map((d) => d.id).toSet());

  @override
  Future<void> agregar(String usuarioId, String animalId) =>
      _coleccion(usuarioId).doc(animalId).set({
        'animalId': animalId,
        'agregadoEn': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> quitar(String usuarioId, String animalId) =>
      _coleccion(usuarioId).doc(animalId).delete();
}
