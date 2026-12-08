import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/widgets/content_width.dart';

class _Requisito {
  final IconData icono;
  final String titulo;
  final String detalle;

  const _Requisito(this.icono, this.titulo, this.detalle);
}

class RequirementsScreen extends StatelessWidget {
  const RequirementsScreen({super.key});

  static const List<_Requisito> _requisitos = [
    _Requisito(
      Icons.badge_outlined,
      'Ser mayor de edad',
      'Quien adopta debe ser una persona adulta, responsable de la mascota.',
    ),
    _Requisito(
      Icons.medical_services_outlined,
      'Compromiso de esterilización',
      'La mascota se esteriliza cuando tenga la edad adecuada, según indique el veterinario.',
    ),
    _Requisito(
      Icons.home_outlined,
      'Contar con un hogar adecuado',
      'Un espacio seguro, con comida, agua y refugio para la mascota.',
    ),
    _Requisito(
      Icons.volunteer_activism_outlined,
      'Aceptar seguimiento posterior a la adopción',
      'Quien publica puede preguntar cómo se encuentra la mascota después de la adopción.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Requisitos para adoptar')),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: c.surface,
                    child: Icon(Icons.pets, color: c.primary, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Antes de adoptar',
                          style: t.titleLarge?.copyWith(
                            color: c.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Adoptar es un compromiso de por vida. Revisa estos requisitos antes de contactar a quien publica.',
                          style: t.bodyMedium?.copyWith(
                            color: c.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            for (var i = 0; i < _requisitos.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: c.primary,
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              color: c.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _requisitos[i].titulo,
                                style: t.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2B1B14),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(_requisitos[i].detalle),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(_requisitos[i].icono, color: c.primary),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.catalog),
              icon: const Icon(Icons.pets),
              label: const Text('Ver mascotas disponibles'),
            ),
          ],
        ),
      ),
    );
  }
}
