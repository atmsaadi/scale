import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../routes/route_names.dart';
import '../../../../shared/widgets/scale_bottom_nav_bar.dart';
import '../../../../shared/widgets/scale_app_bar.dart';
import '../../../../shared/widgets/profile_avatar.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/profile_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final logisticsAsync = ref.watch(logisticsControllerProvider);

    String userName = 'Alex Mercer';
    String userPhone = '+33 6 12 34 56 78';
    if (authState is Authenticated) {
      userName = authState.user.fullName;
      userPhone = authState.user.phone;
    }

    return Scaffold(
      appBar: const ScaleAppBar(showBackButton: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Paramètres', style: AppTextStyles.screenTitle),
            const SizedBox(height: 8),
            const Text(
              'Gérez votre compte et votre boutique',
              style: AppTextStyles.screenSubtitle,
            ),
            const SizedBox(height: 32),

            // 1. CARTE UTILISATEUR
            _buildSettingsCard(
              onTap: () => context.push(RouteNames.profile),
              child: Row(
                children: [
                  ProfileAvatar(name: userName, radius: 24, isDark: true),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(userPhone, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 2. CARTE SÉCURITÉ
            _buildSettingsCard(
              onTap: () => context.push(RouteNames.changePassword),
              child: Row(
                children: [
                  _buildIconContainer(Icons.shield_outlined),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sécurité', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('Modifier le mot de passe, sessions actives', style: AppTextStyles.bodySmall.copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 3. CARTE LIVRAISON
            _buildSettingsCard(
              onTap: () => context.push(RouteNames.delivery),
              child: Row(
                children: [
                  _buildIconContainer(Icons.local_shipping_outlined),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Livraison', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        logisticsAsync.when(
                          data: (rates) => Text(
                            '${rates.length} zones de livraison configurées',
                            style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
                          ),
                          loading: () => const Text('Chargement...', style: TextStyle(fontSize: 12)),
                          error: (_, __) => const Text('Erreur logistique', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),

            const SizedBox(height: 48),

            // BOUTON DÉCONNEXION
            ElevatedButton(
              onPressed: () => ref.read(authControllerProvider).logout(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFE4E4),
                foregroundColor: AppColors.error,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded, size: 20),
                  SizedBox(width: 12),
                  Text('Déconnexion', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),

            const SizedBox(height: 32),
            const Text(
              'Scale Version 2',
              style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const ScaleBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildSettingsCard({required Widget child, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _buildIconContainer(IconData icon) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: Color(0xFFF1F5F9),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.textPrimary, size: 22),
    );
  }
}
