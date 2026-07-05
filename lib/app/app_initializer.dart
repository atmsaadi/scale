import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../core/database/supabase_client.dart';
import 'dependency_injection.dart';

// --------------------------------------------------------------------------
// Cette classe sert de "salle de préparation" avant que l'application ne s'ouvre.
// On y met tout ce qui doit être prêt AVANT que l'utilisateur ne voie le premier écran.
// --------------------------------------------------------------------------
class AppInitializer {
  /// Point d'entrée pour toutes les opérations asynchrones (qui prennent du temps)
  /// nécessaires avant le démarrage de l'application.
  static Future<void> initialize() async {
    // 1. On s'assure que le "moteur" de Flutter est bien démarré.
    // C'est indispensable pour interagir avec le système du téléphone
    // (pour lire des fichiers, accéder à internet, etc.).
    WidgetsFlutterBinding.ensureInitialized();

    // 2. Initialisation des formats de date (pour afficher "juin" au lieu de "June")
    await initializeDateFormatting('fr', null);

    // 3. Initialisation de "l'injection de dépendances" (Dependency Injection).
    // Imagine que c'est une boîte à outils centrale : on prépare ici
    // tous les outils (services) dont l'application aura besoin plus tard,
    // pour ne pas avoir à les recréer à chaque fois.
    await DependencyInjection.init();

    // 4. Initialisation de Supabase et des variables d'environnement (.env).
    // Supabase est notre base de données (backend). On la connecte ici
    // pour pouvoir vérifier si l'utilisateur est connecté, télécharger des données, etc.
    await SupabaseClientManager.initialize();
  }
}
