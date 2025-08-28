import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'firebase_options.dart';
import 'ui/home_page.dart';

import 'package:otaku_tracker/services/providers.dart';

import 'package:otaku_tracker/ui/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Charger les variables d'environnement avant toute utilisation des services
  await dotenv.load(fileName: '.env');
  // Initialiser Hive pour graphql_flutter (nécessaire pour GraphQLCache/HiveStore)
  await initHiveForFlutter();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red, // Couleur vibrante rouge pour le thème
          brightness: Brightness.dark,
        ),
      ),
      home: Consumer(
        builder: (context, ref, child) {
          final authState = ref.watch(authStateChangesProvider);
          return authState.when(
            loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) =>
                Scaffold(body: Center(child: Text('Error: $error'))),
            data: (user) {
              if (user != null) {
                return const HomePage(); // Assurez-vous que HomePage est votre page d'accueil actuelle
              }
              return const LoginPage();
            },
          );
        },
      ),
    );
  }
}
