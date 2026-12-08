import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/animal.dart';
import '../../data/animal_repository.dart';
import '../../core/widgets/animal_card.dart';
import '../../core/widgets/filter_bar.dart';
import '../../core/widgets/content_width.dart';
import '../../core/routes/app_routes.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Stream<List<Animal>> animales;
  String busqueda = '';
  final Map<String, String> filtros = {};

  @override
  void initState() {
    super.initState();
    animales = context.read<AnimalRepository>().observarAnimales();
  }

  List<Animal> filtrar(List<Animal> lista) {
    return lista.where((animal) {
      final coincideNombre = animal.nombre.toLowerCase().contains(
        busqueda.toLowerCase().trim(),
      );

      final coincideEspecie =
          (filtros['especie'] ?? 'Todos') == 'Todos' ||
          animal.especie == filtros['especie'];

      final coincideEdad =
          (filtros['edad'] ?? 'Todos') == 'Todos' ||
          animal.edad == filtros['edad'];

      final coincideTamano =
          (filtros['tamano'] ?? 'Todos') == 'Todos' ||
          animal.tamano == filtros['tamano'];

      final coincideOrigen =
          (filtros['origen'] ?? 'Todos') == 'Todos' ||
          animal.origen == filtros['origen'];

      return coincideNombre &&
          coincideEspecie &&
          coincideEdad &&
          coincideTamano &&
          coincideOrigen;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mascotas'),
        actions: [
          IconButton(
            tooltip: 'Mis favoritos',
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.favorites),
          ),
          IconButton(
            tooltip: 'Publicar',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.publish),
          ),
        ],
      ),
      body: ContentWidth(
        child: StreamBuilder<List<Animal>>(
          stream: animales,
          builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60),
                  const SizedBox(height: 16),
                  const Text('No se pudieron cargar las mascotas'),
                  const SizedBox(height: 8),
                  const Text('Comprueba tu conexión a internet'),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      setState(() {
                        animales = context
                            .read<AnimalRepository>()
                            .observarAnimales();
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando mascotas...'),
                ],
              ),
            );
          }

            final lista = filtrar(snapshot.data!);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilterBar(
                    busqueda: busqueda,
                    onBusqueda: (valor) {
                      setState(() => busqueda = valor);
                    },
                    filtros: filtros,
                    onFiltro: (campo, valor) {
                      setState(() => filtros[campo] = valor);
                    },
                  ),
                ),
                Expanded(
                  child: lista.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            snapshot.data!.isEmpty
                                ? Icons.pets
                                : Icons.search_off,
                            size: 64,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            snapshot.data!.isEmpty
                                ? 'Aún no hay mascotas publicadas'
                                : 'No encontramos mascotas',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            snapshot.data!.isEmpty
                                ? 'Las mascotas publicadas aparecerán aquí'
                                : 'Prueba con otro nombre o cambia los filtros',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                      : ListView.builder(
                          itemCount: lista.length,
                          itemBuilder: (context, index) {
                            final animal = lista[index];

                            return AnimalCard(
                              animal: animal,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/detail',
                                  arguments: animal,
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}