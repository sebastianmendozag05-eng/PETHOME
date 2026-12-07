import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';

import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.primaryContainer, c.surface],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                // En pantallas bajas se desplaza en lugar de desbordarse.
                child: LayoutBuilder(
                  builder: (context, caja) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: caja.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            const Spacer(flex: 2),
                            Container(
                              decoration: BoxDecoration(
                                color: c.surface,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: c.primary.withValues(alpha: 0.25),
                                    blurRadius: 32,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/logo.jpg',
                                  width: 160,
                                  height: 160,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Icon(
                                    Icons.pets,
                                    size: 88,
                                    color: c.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'PETHOME',
                              style: t.displaySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: 4,
                                color: c.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Adopta, no abandones',
                              style: t.titleMedium?.copyWith(
                                color: c.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                Chip(
                                  avatar: Icon(Icons.search, size: 18),
                                  label: Text('Explora'),
                                ),
                                Chip(
                                  avatar: Icon(Icons.favorite, size: 18),
                                  label: Text('Guarda favoritos'),
                                ),
                                Chip(
                                  avatar: Icon(Icons.add_circle, size: 18),
                                  label: Text('Publica'),
                                ),
                              ],
                            ),
                            const Spacer(flex: 3),
                            FilledButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.catalog,
                              ),
                              child: const Text('Comenzar'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.requirements,
                              ),
                              child: const Text('Requisitos para adoptar'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.favorites,
                              ),
                              child: const Text('Mis favoritos'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.publish,
                              ),
                              child: const Text('Publicar un animal'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  context.read<AuthProvider>().logout(),
                              child: const Text('Cerrar sesión'),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Tizayuca, Hidalgo',
                              style: t.bodySmall?.copyWith(
                                color: c.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
