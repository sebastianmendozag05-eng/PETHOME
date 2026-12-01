import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'data/animal_repository.dart';
import 'data/local_animal_repository.dart';
import 'features/favorites/favorites_provider.dart';
import 'features/auth/auth_provider.dart';
import 'data/auth_repository.dart';

Future <void> main() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PethomeApp());
}

class PethomeApp extends StatelessWidget {
  const PethomeApp({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<AnimalRepository>(create: (_) => LocalAnimalRepository()),
      ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider(AuthRepository())),
    ],
    child: MaterialApp(
      title: 'PETHOME',
      debugShowCheckedModeBanner: false,
      theme: buildPethomeTheme(),
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    ),
  );
}
