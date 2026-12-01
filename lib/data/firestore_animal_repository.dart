import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:pethome/models/animal.dart';
import 'animal_repository.dart';

class FirestoreAnimalRepository implements AnimalRepository {
  final _col = FirebaseFirestore.instance.collection('pets');

  List<Animal> _mapear(QuerySnapshot<Map<String, dynamic>> snap) {
    final lista = snap.docs
        .map((d) => Animal.fromMap(d.data(), id: d.id))
        .toList();
    lista.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
    return lista;
  }

  @override
  Future<List<Animal>> obtenerAnimales() async => _mapear(await _col.get());

  @override
  Stream<List<Animal>> observarAnimales() => _col.snapshots().map(_mapear);

  @override
  Future<void> agregarAnimal(Animal animal) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Debes iniciar sesión para publicar.');
    await _col.add({
      ...animal.toMap(),
      'ownerId': uid,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  @override
  Future<void> actualizarAnimal(Animal animal) =>
      _col.doc(animal.id).update(animal.toMap());

  @override
  Future<void> eliminarAnimal(String id) => _col.doc(id).delete();
}