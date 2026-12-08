import 'package:flutter/material.dart';
import 'package:pethome/core/widgets/content_width.dart';
import 'package:provider/provider.dart';
import 'package:pethome/data/animal_repository.dart';
import 'package:pethome/models/animal.dart';
import 'package:pethome/core/widgets/animal_card.dart';

import 'favorites_provider.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Animal>> _animales;

  @override
  void initState() {
    super.initState();
    _animales = context.read<AnimalRepository>().obtenerAnimales();
  }

  void _reintentar() {
    setState(() {
      _animales = context.read<AnimalRepository>().obtenerAnimales();
    });
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritesProvider>();

    Widget aviso(IconData icono, String texto) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(texto, textAlign: TextAlign.center),
          ],
        ),
      ),
    );

    final Widget? estadoFavoritos = favoritos.cargando
        ? const Center(child: CircularProgressIndicator())
        : !favoritos.haySesion
        ? aviso(Icons.lock_outline, 'Inicia sesión para ver tus favoritos.')
        : favoritos.error != null
        ? aviso(Icons.cloud_off, favoritos.error!)
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: ContentWidth(
        child:
            estadoFavoritos ??
            FutureBuilder<List<Animal>>(
              future: _animales,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Cargando favoritos...'),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No se pudieron cargar los favoritos',
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Comprueba tu conexión e intenta nuevamente',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _reintentar,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final lista = (snapshot.data ?? [])
                    .where((a) => favoritos.isFavorite(a.id))
                    .toList();

                if (lista.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 64,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aún no tienes favoritos',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Guarda las mascotas que te interesen desde el catálogo.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => Navigator.pushReplacementNamed(
                              context,
                              '/catalog',
                            ),
                            icon: const Icon(Icons.pets),
                            label: const Text('Explorar mascotas'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: lista.length,
                  itemBuilder: (context, i) {
                    final a = lista[i];
                    return AnimalCard(
                      animal: a,
                      onTap: () =>
                          Navigator.pushNamed(context, '/detail', arguments: a),
                    );
                  },
                );
              },
            ),
      ),
    );
  }
}