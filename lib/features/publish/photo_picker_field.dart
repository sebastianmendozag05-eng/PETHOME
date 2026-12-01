import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Recuadro para elegir la foto de la mascota y ver la vista previa.
class PhotoPickerField extends StatelessWidget {
  final Uint8List? vistaPrevia;
  final String? error;
  final bool habilitado;
  final ValueChanged<ImageSource> alElegir;
  final VoidCallback alQuitar;

  const PhotoPickerField({
    super.key,
    required this.vistaPrevia,
    required this.alElegir,
    required this.alQuitar,
    this.error,
    this.habilitado = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final borde = error == null ? color.outline : color.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Foto de la mascota',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: color.primaryContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borde),
            ),
            clipBehavior: Clip.antiAlias,
            child: vistaPrevia == null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          size: 48,
                          color: color.primary,
                        ),
                        const SizedBox(height: 8),
                        const Text('Agrega una foto clara del animal'),
                      ],
                    ),
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(vistaPrevia!, fit: BoxFit.cover),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton.filledTonal(
                          tooltip: 'Quitar foto',
                          icon: const Icon(Icons.close),
                          onPressed: habilitado ? alQuitar : null,
                        ),
                      ),
                    ],
                  ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 12),
              child: Text(
                error!,
                style: TextStyle(color: color.error, fontSize: 12),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galería'),
                  onPressed: habilitado
                      ? () => alElegir(ImageSource.gallery)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Cámara'),
                  onPressed: habilitado
                      ? () => alElegir(ImageSource.camera)
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
