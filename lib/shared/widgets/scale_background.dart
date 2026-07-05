import 'package:flutter/material.dart';

/// --------------------------------------------------------------------------
/// [ScaleBackground] est un widget qui affiche l'image de fond officielle 
/// de l'application Scale. Il est conçu pour envelopper le contenu global.
/// --------------------------------------------------------------------------
class ScaleBackground extends StatelessWidget {
  final Widget child;

  const ScaleBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Image de fond avec gestion d'erreur
        Positioned.fill(
          child: Image.asset(
            'design-system/assets/Fond.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              // Fond de secours si l'image est manquante
              return Container(
                color: const Color(0xFFF3F4F6),
              );
            },
          ),
        ),
        // Le contenu de l'application par-dessus
        child,
      ],
    );
  }
}
