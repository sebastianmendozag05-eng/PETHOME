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

  final _fotos = PhotoStorageService();
  XFile? _foto;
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

  /// Valida, sube la foto a Storage y guarda la publicación en Firestore.
  Future<void> _enviar() async {
    final formularioValido = _formKey.currentState!.validate();
    setState(() => _errorFoto = _foto == null ? 'Agrega una foto' : null);
    if (!formularioValido || _foto == null) return;

    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) {
      _avisar('Inicia sesión para publicar un animal.');
      return;
    }

    final repo = context.read<AnimalRepository>();
    setState(() {
      _guardando = true;
      _progreso = 0;
    });

    String? urlFoto;
    try {
      urlFoto = await _fotos.subirFoto(
        _foto!,
        propietarioId: usuario.uid,
        alProgresar: (p) {
          if (mounted) setState(() => _progreso = p);
        },
      );
      await repo.agregarAnimal(_crearAnimal(urlFoto));
    } on PhotoStorageException catch (e) {
      _avisar(e.mensaje);
      if (mounted) setState(() => _guardando = false);
      return;
    } catch (_) {
      // La foto ya se subió pero la publicación no: se borra para no
      // dejar archivos huérfanos en Storage.
      if (urlFoto != null) {
        await _fotos.eliminarFoto(urlFoto).catchError((_) {});
      }
      _avisar('No se pudo publicar. Revisa tu conexión e intenta de nuevo.');
      if (mounted) setState(() => _guardando = false);
      return;
    }

    if (!mounted) return;
    _avisar('Animal publicado');
    Navigator.pop(context);
  }

  Animal _crearAnimal(String urlFoto) {
    final requisitos = _requisitos.text
        .split('\n')
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .toList();

    return Animal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nombre: _nombre.text.trim(),
      especie: _especie!,
      edad: _edad!,
      tamano: _tamano!,
      origen: _origen!,
      descripcion: _descripcion.text.trim(),
      imagen: '',
      photoUrl: urlFoto,
      contacto: _contacto.text.trim(),
      requisitos: requisitos.isEmpty
          ? ['Compromiso de cuidado responsable']
          : requisitos,
    );
  }

  Widget _desplegable({
    required String label,
    required List<String> opciones,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: null,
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
    // Mientras se publica no se puede salir, para no dejar la subida a medias.
    return PopScope(
      canPop: !_guardando,
      child: Scaffold(
        appBar: AppBar(title: const Text('Publicar animal')),
        body: ContentWidth(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PhotoPickerField(
                  vistaPrevia: _vistaPrevia,
                  error: _errorFoto,
                  habilitado: !_guardando,
                  alElegir: _elegirFoto,
                  alQuitar: () => setState(() {
                    _foto = null;
                    _vistaPrevia = null;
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
                  onChanged: (v) => _especie = v,
                ),
                _desplegable(
                  label: 'Edad',
                  opciones: const ['cría', 'joven', 'adulto'],
                  onChanged: (v) => _edad = v,
                ),
                _desplegable(
                  label: 'Tamaño',
                  opciones: const ['pequeño', 'mediano', 'grande'],
                  onChanged: (v) => _tamano = v,
                ),
                _desplegable(
                  label: 'Origen',
                  opciones: const ['particular', 'albergue'],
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
                    value: _progreso < 1 ? _progreso : null,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _progreso < 1
                        ? 'Subiendo foto… ${(_progreso * 100).round()} %'
                        : 'Guardando publicación…',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  onPressed: _guardando ? null : _enviar,
                  child: Text(_guardando ? 'Publicando…' : 'Publicar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}