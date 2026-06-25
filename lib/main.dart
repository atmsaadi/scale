import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'app/app_initializer.dart';

// --------------------------------------------------------------------------
// C'est le point d'entrée principal de ton application (la fonction "main").
// Quand tu lances l'application sur ton téléphone ou sur le web, c'est ce code
// qui est exécuté en tout premier. "async" veut dire qu'on peut faire des
// tâches en arrière-plan avant d'afficher l'interface.
// --------------------------------------------------------------------------
void main() async {
  // 1. On initialise les bases de l'application (comme Supabase pour la base
  //    de données, les injections de dépendance, etc.) avant de dessiner quoi que ce soit.
  //    Le mot-clé "await" dit "Attends que ça soit fini avant de passer à la suite".
  await AppInitializer.initialize();

  // 2. On lance l'application visuelle avec "runApp".
  //    On enveloppe notre "ScaleApp" avec un "ProviderScope".
  //    Le ProviderScope vient de Riverpod : c'est la boîte qui va garder en mémoire
  //    toutes les données globales (l'utilisateur connecté, le panier, etc.) pour
  //    qu'on y ait accès partout dans l'application.
  runApp(
    const ProviderScope(
      child: ScaleApp(),
    ),
  );
}
