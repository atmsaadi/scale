import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'profile_avatar.dart';

/// --------------------------------------------------------------------------
/// [ProfilePopover] est un menu flottant Premium (Material 3).
/// Il s'affiche sous l'avatar et permet d'accéder au profil, aux réglages et à la déconnexion.
/// --------------------------------------------------------------------------
class ProfilePopover extends StatelessWidget {
  final String userName;
  final Widget? avatar;
  final VoidCallback onProfileTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onAboutTap;
  final VoidCallback onLogoutTap;
  final Widget child;

  const ProfilePopover({
    super.key,
    required this.userName,
    this.avatar,
    required this.onProfileTap,
    required this.onSettingsTap,
    required this.onAboutTap,
    required this.onLogoutTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      alignmentOffset: const Offset(-240, 10), // Ajusté pour s'aligner sous l'avatar à droite
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(Colors.white),
        elevation: WidgetStateProperty.all(12),
        shadowColor: WidgetStateProperty.all(Colors.black.withValues(alpha: 0.15)),
        surfaceTintColor: WidgetStateProperty.all(Colors.white),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
        ),
        padding: WidgetStateProperty.all(EdgeInsets.zero),
      ),
      menuChildren: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 280, maxWidth: 280),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. SECTION IDENTITÉ (Cliquable vers Profil)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    // Fermer le menu avant de naviguer
                    // MenuAnchor.of(context).close(); // Ne fonctionne pas directement ici car context est extérieur
                    onProfileTap();
                  },
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        avatar ?? ProfileAvatar(name: userName, radius: 20, isDark: false),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            userName,
                            style: AppTextStyles.label.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Divider(height: 1, color: Color(0xFFF1F5F9)),

              // 2. SECTION ACTIONS (Paramètres, À propos)
              const SizedBox(height: 8),
              _buildMenuItem(
                icon: Icons.settings_rounded,
                label: 'Paramètres',
                onTap: onSettingsTap,
              ),
              _buildMenuItem(
                icon: Icons.info_outline_rounded,
                label: 'À propos',
                onTap: onAboutTap,
              ),
              const SizedBox(height: 8),

              const Divider(height: 1, color: Color(0xFFF1F5F9)),

              // 3. SECTION DÉCONNEXION
              const SizedBox(height: 8),
              _buildMenuItem(
                icon: Icons.logout_rounded,
                label: 'Déconnexion',
                onTap: onLogoutTap,
                isDestructive: true,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
      builder: (context, controller, childWidget) {
        return GestureDetector(
          onTap: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          child: child,
        );
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.error : AppColors.textPrimary;
    final iconColor = isDestructive ? AppColors.error : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 2.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          hoverColor: isDestructive 
              ? AppColors.error.withValues(alpha: 0.05) 
              : Colors.black.withValues(alpha: 0.03),
          splashColor: isDestructive 
              ? AppColors.error.withValues(alpha: 0.1) 
              : Colors.black.withValues(alpha: 0.05),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(icon, size: 22, color: iconColor),
                const SizedBox(width: 16),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
