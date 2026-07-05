import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/shared/widgets/scale_app_bar.dart';
import 'package:scale/shared/widgets/scale_bottom_nav_bar.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const ScaleAppBar(showBackButton: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.l),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.chat_bubble_outline_rounded,
                size: 64,
                color: AppColors.textSecondary.withValues(alpha: 0.3),
              ),
              const SizedBox(height: AppDimensions.l),
              const Text(
                'Commercial IA actif',
                style: AppTextStyles.sectionTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.xs),
              const Text(
                'Prêt à convertir vos messages WhatsApp en ventes.',
                style: AppTextStyles.bodySecondary,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const ScaleBottomNavBar(currentIndex: 0),
    );
  }
}
