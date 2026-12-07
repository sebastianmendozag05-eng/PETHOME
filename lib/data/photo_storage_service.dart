import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Error con un mensaje listo para mostrar al usuario.
class PhotoStorageException implements Exception {
  final String mensaje;
  const PhotoStorageException(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Selecciona fotos del dispositivo y las guarda en Firebase Storage.
///
/// Las fotos se guardan en `mascotas/{propietario}/{marca de tiempo}.{ext}`
/// y se devuelve la URL de descarga, que es lo que se guarda en Firestore.
class PhotoStorageService {
  static const int tamanoMaximoBytes = 5 * 1024 * 1024; // 5 MB

  final FirebaseStorage? _storageInyectado;
  final ImagePicker _picker;

  PhotoStorageService({FirebaseStorage? storage, ImagePicker? picker})
    : _storageInyectado = storage,
      _picker = picker ?? ImagePicker();

  // Se obtiene al usarlo para no exigir Firebase al crear el servicio.
  FirebaseStorage get _storage => _storageInyectado ?? FirebaseStorage.instance;

  /// Abre la galería o la cámara. Devuelve null si el usuario cancela.
  Future<XFile?> seleccionarFoto(ImageSource origen) async {
    try {
      return await _picker.pickImage(
        source: origen,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
    } catch (_) {
      throw const PhotoStorageException(
        'No se pudo abrir la galería o la cámara. Revisa los permisos.',
      );
    }
  }

  /// Sube la foto y devuelve su URL de descarga.
  ///
  /// [alProgresar] recibe valores entre 0 y 1 para mostrar el avance.
  Future<String> subirFoto(
    XFile foto, {
    required String propietarioId,
    void Function(double progreso)? alProgresar,
  }) async {
    final bytes = await foto.readAsBytes();
    if (bytes.length > tamanoMaximoBytes) {
      throw const PhotoStorageException(
        'La foto pesa más de 5 MB. Elige otra imagen.',
      );
    }

    final extension = _extension(foto.name);
    final ruta =
        'mascotas/$propietarioId/${DateTime.now().millisecondsSinceEpoch}.$extension';
    final ref = _storage.ref(ruta);

    try {
      final tarea = ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/$extension'),
      );
      final suscripcion = tarea.snapshotEvents.listen((s) {
        if (s.totalBytes > 0) alProgresar?.call(s.bytesTransferred / s.totalBytes);
      });
      try {
        await tarea;
      } finally {
        await suscripcion.cancel();
      }
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw PhotoStorageException(_mensajeDeError(e.code));
    }
  }

  /// Borra una foto a partir de su URL. Si ya no existe, no hace nada.
  Future<void> eliminarFoto(String url) async {
    if (!esUrlRemota(url)) return;
    try {
      await _storage.refFromURL(url).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') {
        throw PhotoStorageException(_mensajeDeError(e.code));
      }
    }
  }

  static bool esUrlRemota(String ruta) =>
      ruta.startsWith('http://') || ruta.startsWith('https://');

  static String _extension(String nombre) {
    final ext = nombre.split('.').last.toLowerCase();
    if (ext == 'jpg') return 'jpeg';
    return const ['jpeg', 'png', 'webp', 'gif'].contains(ext) ? ext : 'jpeg';
  }

  static String _mensajeDeError(String codigo) => switch (codigo) {
    'unauthorized' || 'unauthenticated' =>
      'No tienes permiso para subir fotos. Inicia sesión de nuevo.',
    'canceled' => 'La subida de la foto se canceló.',
    'quota-exceeded' => 'Se alcanzó el límite de almacenamiento.',
    'retry-limit-exceeded' =>
      'No hay conexión estable. Intenta subir la foto otra vez.',
    _ => 'No se pudo subir la foto. Intenta de nuevo.',
  };
}
