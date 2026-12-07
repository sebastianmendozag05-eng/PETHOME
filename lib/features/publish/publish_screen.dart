import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/widgets/content_width.dart';

import 'package:provider/provider.dart';
import 'package:pethome/core/widgets/custom_text_field.dart';
import 'package:pethome/data/animal_repository.dart';
import 'package:pethome/data/photo_storage_service.dart';
import 'package:pethome/models/animal.dart';

import 'photo_picker_field.dart';

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _descripcion = TextEditingController();
  final _contacto = TextEditingController();
  final _requisitos = TextEditingController();

  String? _especie, _edad, _tamano, _origen;
  Animal? _editando;
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Animal) {
      _editando = arg;
      _nombre.text = arg.nombre;
      _descripcion.text = arg.descripcion;
      _contacto.text = arg.contacto;
      _requisitos.text = arg.requisitos.join('\n');
      _especie = arg.especie;
      _edad = arg.edad;
      _tamano = arg.tamano;
      _origen = arg.origen;
      _fotoActual = arg.foto;
    }
  }

  final _fotos = PhotoStorageService();
  XFile? _foto;
  String _fotoActual = ''; // foto guardada del animal que se edita
  Uint8List? _vistaPrevia;
  String? _errorFoto;
  bool _guardando = false;
  double _progreso = 0;

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _contacto.dispose();
    _requisitos.dispose();
    super.dispose();
  }

  String? _obligatorio(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  String? _validarContacto(String? v) {
    final texto = v?.trim() ?? '';
    if (texto.isEmpty) return 'Campo obligatorio';
    final esTelefono = RegExp(r'^\d{10}$').hasMatch(texto);
    final esCorreo = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(texto);
    if (!esTelefono && !esCorreo) {
      return 'Escribe un teléfono de 10 dígitos o un correo válido';
    }
    return null;
  }

  Future<void> _elegirFoto(ImageSource origen) async {
    try {
      final foto = await _fotos.seleccionarFoto(origen);
      if (foto == null) return; // el usuario canceló
      final bytes = await foto.readAsBytes();
      if (!mounted) return;
      setState(() {
        _foto = foto;
        _vistaPrevia = bytes;
        _errorFoto = null;
      });
    } on PhotoStorageException catch (e) {
      _avisar(e.mensaje);
    }
  }

  void _avisar(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  bool get _tieneFoto => _foto != null || _fotoActual.isNotEmpty;

  /// Valida, sube la foto a Storage (si se eligió una nueva) y guarda la
  /// publicación en Firestore. Sirve para publicar y para editar.
  Future<void> _enviar() async {
    final formularioValido = _formKey.currentState!.validate();
    setState(() => _errorFoto = _tieneFoto ? null : 'Agrega una foto');
    if (!formularioValido || !_tieneFoto) return;

    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) {
      _avisar('Inicia sesión para publicar un animal.');
      return;
    }

    final repo = context.read<AnimalRepository>();
    final editando = _editando;
    setState(() {
      _guardando = true;
      _progreso = 0;
    });

    String? urlNueva;
    late final Animal animal;
    try {
      if (_foto != null) {
        urlNueva = await _fotos.subirFoto(
          _foto!,
          propietarioId: usuario.uid,
          alProgresar: (p) {
            if (mounted) setState(() => _progreso = p);
          },
        );
      }
      animal = _crearAnimal(urlNueva);
      if (editando != null) {
        await repo.actualizarAnimal(animal);
      } else {
        await repo.agregarAnimal(animal);
      }
    } on PhotoStorageException catch (e) {
      _avisar(e.mensaje);
      if (mounted) setState(() => _guardando = false);
      return;
    } catch (_) {
      // La foto ya se subió pero la publicación no: se borra para no
      // dejar archivos huérfanos en Storage.
      if (urlNueva != null) {
        await _fotos.eliminarFoto(urlNueva).catchError((_) {});
      }
      _avisar('No se pudo guardar. Revisa tu conexión e intenta de nuevo.');
      if (mounted) setState(() => _guardando = false);
      return;
    }

    // Al cambiar la foto de una publicación, la anterior ya no se usa.
    if (editando != null &&
        urlNueva != null &&
        editando.photoUrl.isNotEmpty) {
      await _fotos.eliminarFoto(editando.photoUrl).catchError((_) {});
    }

    if (!mounted) return;
    _avisar(editando != null ? 'Cambios guardados' : 'Animal publicado');
    Navigator.pop(context, animal);
  }

  /// [urlNueva] es la foto recién subida; si es null se conserva la actual.
  Animal _crearAnimal(String? urlNueva) {
    final requisitos = _requisitos.text
        .split('\n')
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .toList();

    final editando = _editando;
    return Animal(
      id: editando?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombre.text.trim(),
      especie: _especie!,
      edad: _edad!,
      tamano: _tamano!,
      origen: _origen!,
      descripcion: _descripcion.text.trim(),
      imagen: urlNueva != null ? '' : (editando?.imagen ?? ''),
      photoUrl: urlNueva ?? (editando?.photoUrl ?? ''),
      contacto: _contacto.text.trim(),
      requisitos: requisitos.isEmpty
          ? ['Compromiso de cuidado responsable']
          : requisitos,
      ownerId: editando?.ownerId ?? '',
      createdAt: editando?.createdAt,
    );
  }

  Widget _desplegable({
    required String label,
    required List<String> opciones,
    required ValueChanged<String?> onChanged,
    String? valorInicial,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: valorInicial,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: opciones
            .map((o) => DropdownMenuItem(value: o, child: Text(o)))
            .toList(),
        onChanged: onChanged,
        validator: (v) => v == null ? 'Selecciona una opción' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = _editando != null;
    // Mientras se guarda no se puede salir, para no dejar la subida a medias.
    return PopScope(
      canPop: !_guardando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(esEdicion ? 'Editar animal' : 'Publicar animal'),
        ),
        body: ContentWidth(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PhotoPickerField(
                  vistaPrevia: _vistaPrevia,
                  fotoActual: _fotoActual,
                  error: _errorFoto,
                  habilitado: !_guardando,
                  alElegir: _elegirFoto,
                  alQuitar: () => setState(() {
                    _foto = null;
                    _vistaPrevia = null;
                    _fotoActual = '';
                  }),
                ),
                CustomTextField(
                  label: 'Nombre',
                  controller: _nombre,
                  validator: _obligatorio,
                ),
                _desplegable(
                  label: 'Especie',
                  opciones: const ['perro', 'gato'],
                  valorInicial: _especie,
                  onChanged: (v) => _especie = v,
                ),
                _desplegable(
                  label: 'Edad',
                  opciones: const ['cría', 'joven', 'adulto'],
                  valorInicial: _edad,
                  onChanged: (v) => _edad = v,
                ),
                _desplegable(
                  label: 'Tamaño',
                  opciones: const ['pequeño', 'mediano', 'grande'],
                  valorInicial: _tamano,
                  onChanged: (v) => _tamano = v,
                ),
                _desplegable(
                  label: 'Origen',
                  opciones: const ['particular', 'albergue'],
                  valorInicial: _origen,
                  onChanged: (v) => _origen = v,
                ),
                CustomTextField(
                  label: 'Descripción',
                  controller: _descripcion,
                  maxLines: 4,
                  validator: _obligatorio,
                ),
                CustomTextField(
                  label: 'Contacto',
                  hint: 'Teléfono (10 dígitos) o correo',
                  controller: _contacto,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validarContacto,
                ),
                CustomTextField(
                  label: 'Requisitos (uno por línea, opcional)',
                  controller: _requisitos,
                  maxLines: 3,
                ),
                if (_guardando) ...[
                  LinearProgressIndicator(
                    value: _foto != null && _progreso < 1 ? _progreso : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _foto != null && _progreso < 1
                        ? 'Subiendo foto… ${(_progreso * 100).round()} %'
                        : 'Guardando publicación…',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  onPressed: _guardando ? null : _enviar,
                  child: Text(
                    _guardando
                        ? 'Guardando…'
                        : (esEdicion ? 'Guardar cambios' : 'Publicar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
