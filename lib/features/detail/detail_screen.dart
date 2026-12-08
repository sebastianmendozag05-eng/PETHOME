import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/utils/texto.dart';
import '../../core/widgets/animal_image.dart';
import '../../core/widgets/content_width.dart';
import '../../data/animal_repository.dart';
import '../../data/photo_storage_service.dart';
import '../../models/animal.dart';
import '../auth/auth_provider.dart';
import '../favorites/favorites_provider.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Animal? _animal;
  bool _eliminando = false;

  Future<void> _editar(Animal animal) async {
    if (_eliminando) return;

    final editado = await Navigator.pushNamed(
      context,
      AppRoutes.publish,
      arguments: animal,
    );

    if (editado is Animal && mounted) {
      setState(() => _animal = editado);
    }
  }

  Future<void> _eliminar(Animal animal) async {
    if (_eliminando) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar publicación'),
        content: Text(
          '¿Seguro que quieres eliminar a ${animal.nombre}? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted || _eliminando) return;

    setState(() => _eliminando = true);

    try {
      await context.read<AnimalRepository>().eliminarAnimal(animal.id);
      // La foto en Storage ya no la usa nadie; si falla no bloquea.
      await PhotoStorageService()
          .eliminarFoto(animal.photoUrl)
          .catchError((_) {});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo eliminar la publicación. Intenta nuevamente.',
          ),
        ),
      );

      return;
    } finally {
      if (mounted) {
        setState(() => _eliminando = false);
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Publicación eliminada'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final argumentos = ModalRoute.of(context)?.settings.arguments;
    final datos = _animal ?? argumentos;

    if (datos is! Animal) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detalle de mascota'),
        ),
        body: Center(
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
                const Text(
                  'No se pudo cargar la información de la mascota',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    '/catalog',
                  ),
                  icon: const Icon(Icons.pets),
                  label: const Text('Volver al catálogo'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final animal = datos;
    final color = Theme.of(context).colorScheme;
    final favs = context.watch<FavoritesProvider>();
    final uid = context.watch<AuthProvider>().user?.uid;
    final esDueno = uid != null && animal.ownerId == uid;

    return PopScope(
      canPop: !_eliminando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(animal.nombre),
          actions: [
            IconButton(
              tooltip: 'Favorito',
              icon: Icon(
                favs.isFavorite(animal.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
              onPressed: _eliminando
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final mensaje = await favs.toggle(animal.id);
                      messenger
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(mensaje)));
                    },
            ),
            if (esDueno)
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit),
                onPressed: _eliminando
                    ? null
                    : () => _editar(animal),
              ),
            if (esDueno)
              IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete),
                onPressed: _eliminando
                    ? null
                    : () => _eliminar(animal),
              ),
          ],
        ),
        body: _eliminando
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Eliminando publicación...'),
                  ],
                ),
              )
            : ContentWidth(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        height: 320,
                        color: color.primaryContainer,
                        child: AnimalImage(
                          ruta: animal.foto,
                          fit: BoxFit.contain,
                          iconSize: 90,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      animal.nombre,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.pets, size: 18),
                          label: Text(animal.especie.capitalizada),
                        ),
                        Chip(
                          avatar: const Icon(Icons.cake_outlined, size: 18),
                          label: Text(animal.edad.capitalizada),
                        ),
                        Chip(
                          avatar: const Icon(Icons.straighten, size: 18),
                          label: Text('Tamaño ${animal.tamano}'),
                        ),
                        Chip(
                          avatar: const Icon(Icons.home_outlined, size: 18),
                          label: Text(animal.origen.capitalizada),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Sobre esta mascota',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(animal.descripcion),
                    const SizedBox(height: 20),
                    const Text(
                      'Requisitos para adoptar',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ...animal.requisitos.map(
                      (requisito) => ListTile(
                        leading: const Icon(
                          Icons.check_circle_outline,
                        ),
                        title: Text(requisito),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: const Icon(Icons.contact_phone_outlined),
                        title: const Text('Contacto'),
                        subtitle: SelectableText(animal.contacto),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
