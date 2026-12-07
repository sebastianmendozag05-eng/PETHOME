import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pethome/data/favorites_repository.dart';
import 'package:pethome/features/favorites/favorites_provider.dart';

class FakeFavoritesRepository implements FavoritesRepository {
  final Map<String, Set<String>> datos = {};
  final _cambios = StreamController<void>.broadcast();
  bool fallar = false;

  @override
  Stream<Set<String>> observarFavoritos(String usuarioId) async* {
    yield {...?datos[usuarioId]};
    await for (final _ in _cambios.stream) {
      yield {...?datos[usuarioId]};
    }
  }

  @override
  Future<void> agregar(String usuarioId, String animalId) async {
    if (fallar) throw Exception('sin conexión');
    datos.putIfAbsent(usuarioId, () => {}).add(animalId);
    _cambios.add(null);
  }

  @override
  Future<void> quitar(String usuarioId, String animalId) async {
    if (fallar) throw Exception('sin conexión');
    datos[usuarioId]?.remove(animalId);
    _cambios.add(null);
  }
}

void main() {
  late FakeFavoritesRepository repo;
  late StreamController<String?> sesion;
  late FavoritesProvider provider;

  setUp(() {
    repo = FakeFavoritesRepository();
    sesion = StreamController<String?>();
    provider = FavoritesProvider(
      repositorio: repo,
      usuarioId: sesion.stream,
    );
  });

  tearDown(() => provider.dispose());

  test('sin sesión no guarda favoritos', () async {
    sesion.add(null);
    await pumpEventQueue();

    expect(provider.haySesion, isFalse);
    expect(await provider.toggle('a1'), contains('Inicia sesión'));
    expect(provider.isFavorite('a1'), isFalse);
  });

  test('guarda y quita favoritos del usuario', () async {
    sesion.add('ana');
    await pumpEventQueue();

    expect(await provider.toggle('a1'), 'Guardado en favoritos');
    expect(provider.isFavorite('a1'), isTrue);
    expect(repo.datos['ana'], {'a1'});

    expect(await provider.toggle('a1'), 'Quitado de favoritos');
    expect(provider.isFavorite('a1'), isFalse);
  });

  test('cada usuario ve solo sus favoritos', () async {
    repo.datos['ana'] = {'a1'};
    repo.datos['luis'] = {'a2'};

    sesion.add('ana');
    await pumpEventQueue();
    expect(provider.favoriteIds, ['a1']);

    sesion.add('luis');
    await pumpEventQueue();
    expect(provider.favoriteIds, ['a2']);

    sesion.add(null);
    await pumpEventQueue();
    expect(provider.favoriteIds, isEmpty);
  });

  test('si falla la red revierte el cambio', () async {
    sesion.add('ana');
    await pumpEventQueue();
    repo.fallar = true;

    expect(await provider.toggle('a1'), contains('No se pudo'));
    expect(provider.isFavorite('a1'), isFalse);
  });
}
