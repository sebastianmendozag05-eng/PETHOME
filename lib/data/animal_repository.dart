import 'package:pethome/models/animal.dart';

abstract class AnimalRepository {
  Future<List<Animal>> obtenerAnimales();
  Future<void> agregarAnimal(Animal animal);
  Stream<List<Animal>> observarAnimales();
  Future<void> actualizarAnimal(Animal animal);
  Future<void> eliminarAnimal(String id);
}