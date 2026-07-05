import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../shared/widgets/scale_background.dart';

// --------------------------------------------------------------------------
// ScaleApp est le widget (composant visuel) "racine" de ton application.
// On utilise "ConsumerWidget" au lieu de "StatelessWidget" pour pouvoir
// lire des données depuis Riverpod (notre gestionnaire d'état/mémoire).
// --------------------------------------------------------------------------
class ScaleApp extends ConsumerWidget {
  // Le "key" est un identifiant unique technique utilisé par Flutter.
  const ScaleApp({super.key});

  // La méthode "build" décrit à quoi ressemble ce composant à l'écran.
  // C'est appelé automatiquement par Flutter.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch nous permet "d'écouter" le router. Si les routes changent,
    // cette partie sera mise à jour automatiquement.
    // Le router contient toutes les "pages" de ton app et comment on navigue
    // de l'une à l'autre (ex: de l'accueil à la page profil).
    final router = ref.watch(routerProvider);

    // MaterialApp.router est le contenant principal du style visuel (Material Design).
    return MaterialApp.router(
      title: 'Scale', // Le nom de l'application (visible dans le multitâche du téléphone)
      debugShowCheckedModeBanner: false, // Enlève la petite bannière rouge "DEBUG" en haut à droite
      theme: AppTheme.lightTheme, // On applique nos couleurs et styles définis dans AppTheme
      routerConfig: router, // On donne notre système de navigation à l'application
      builder: (context, child) {
        return ScaleBackground(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
