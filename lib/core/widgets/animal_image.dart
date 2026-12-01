import 'package:flutter/material.dart';

import '../../data/photo_storage_service.dart';

/// Muestra la foto de una mascota.
///
/// Acepta una ruta de `assets/images/` (animales de ejemplo) o una URL de
/// Firebase Storage (animales publicados). Mientras descarga muestra un
/// indicador de carga y, si falla, un ícono de huella.
class AnimalImage extends StatelessWidget {
  final String ruta;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;
  final double iconSize;

  const AnimalImage({
    super.key,
    required this.ruta,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    Widget respaldo(BuildContext _, Object _, StackTrace? _) => Container(
      width: width,
      height: height,
      color: color.primaryContainer,
      child: Icon(Icons.pets, size: iconSize, color: color.primary),
    );

    if (ruta.isEmpty) return respaldo(context, '', null);

    if (PhotoStorageService.esUrlRemota(ruta)) {
      return Image.network(
        ruta,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        errorBuilder: respaldo,
        loadingBuilder: (context, child, progreso) {
          if (progreso == null) return child;
          final total = progreso.expectedTotalBytes;
          return Container(
            width: width,
            height: height,
            color: color.primaryContainer,
            alignment: Alignment.center,
            child: CircularProgressIndicator(
              value: total == null
                  ? null
                  : progreso.cumulativeBytesLoaded / total,
            ),
          );
        },
      );
    }

    return Image.asset(
      ruta,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: respaldo,
    );
  }
}
