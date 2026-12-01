import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/favorites_repository.dart';

/// Favoritos del usuario con sesión activa, sincronizados con Firestore.
///
/// Escucha los cambios de sesión: al iniciar sesión carga los favoritos de
/// ese usuario y al cerrarla los limpia.
class FavoritesProvider extends ChangeNotifier {
  final FavoritesRepository _repositorio;
  late final StreamSubscription<String?> _sesion;
  StreamSubscription<Set<String>>? _favoritos;

  Set<String> _ids = {};
  String? _usuarioId;
  bool _cargando = true;
  String? _error;

  FavoritesProvider({
    required this._repositorio,
    required Stream<String?> usuarioId,
  }) {
    _sesion = usuarioId.listen(_cambiarUsuario);
  }

  List<String> get favoriteIds => _ids.toList();
  bool get haySesion => _usuarioId != null;
  bool get cargando => _cargando;
  String? get error => _error;

  bool isFavorite(String id) => _ids.contains(id);

  void _cambiarUsuario(String? uid) {
    if (uid == _usuarioId && !_cargando) return;
    _favoritos?.cancel();
    _usuarioId = uid;
    _ids = {};
    _error = null;

    if (uid == null) {
      _cargando = false;
      notifyListeners();
      return;
    }

    _cargando = true;
    notifyListeners();
    _favoritos = _repositorio
        .observarFavoritos(uid)
        .listen(
          (ids) {
            _ids = ids;
            _cargando = false;
            _error = null;
            notifyListeners();
          },
          onError: (_) {
            _cargando = false;
            _error = 'No se pudieron cargar tus favoritos.';
            notifyListeners();
          },
        );
  }

  /// Agrega o quita un favorito y devuelve el mensaje para el usuario.
  ///
  /// El cambio se ve al instante; si Firestore falla, se revierte.
  Future<String> toggle(String id) async {
    final uid = _usuarioId;
    if (uid == null) return 'Inicia sesión para guardar favoritos.';

    final agregar = !_ids.contains(id);
    _ids = {..._ids};
    agregar ? _ids.add(id) : _ids.remove(id);
    notifyListeners();

    try {
      agregar
          ? await _repositorio.agregar(uid, id)
          : await _repositorio.quitar(uid, id);
      return agregar ? 'Guardado en favoritos' : 'Quitado de favoritos';
    } catch (_) {
      _ids = {..._ids};
      agregar ? _ids.remove(id) : _ids.add(id);
      notifyListeners();
      return 'No se pudo actualizar el favorito. Revisa tu conexión.';
    }
  }

  @override
  void dispose() {
    _sesion.cancel();
    _favoritos?.cancel();
    super.dispose();
  }
}
