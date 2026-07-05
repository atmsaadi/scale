import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/modules/auth/presentation/providers/auth_notifier.dart';
import 'package:scale/modules/auth/presentation/providers/auth_state.dart';
import 'package:scale/modules/auth/presentation/controllers/auth_controller.dart';
import 'package:scale/routes/route_names.dart';
import 'profile_avatar.dart';
import 'profile_popover.dart';

class ScaleAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final String? title;
  final Widget? subtitle;

  const ScaleAppBar({
    super.key,
    this.showBackButton = true,
    this.title,
    this.subtitle,
  });

  @override
  Size get preferredSize => const Size.fromHeight(AppDimensions.appBarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    
    String userName = 'A'; 
    if (authState is Authenticated) {
      userName = authState.user.fullName.isNotEmpty ? authState.user.fullName : 'A';
    }

    // Le titre est centré si on a un bouton retour ou un sous-titre
    final bool isCentered = showBackButton || subtitle != null;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: isCentered,
      leadingWidth: showBackButton ? 80 : 0,
      leading: showBackButton 
        ? Center(
            child: InkWell(
              onTap: () => context.pop(),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMax),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                  ],
                ),
                child: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary, size: 20),
              ),
            ),
          )
        : null,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: isCentered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(
            title ?? 'Scale',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -0.8,
            ),
          ),
          if (subtitle != null) subtitle!,
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textSecondary, size: 26),
          onPressed: () {},
        ),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: ProfilePopover(
            userName: userName,
            onProfileTap: () => context.push(RouteNames.profile),
            onSettingsTap: () => context.push(RouteNames.settings),
            onAboutTap: () {},
            onLogoutTap: () => ref.read(authControllerProvider).logout(),
            child: ProfileAvatar(
              name: userName,
              radius: 18,
              isDark: true,
            ),
          ),
        ),
      ],
    );
  }
}
