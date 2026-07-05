import 'package:flutter/material.dart';
import 'package:scale/core/theme/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final bool isDark;

  const ProfileAvatar({
    super.key,
    required this.name,
    this.radius = 18,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: isDark ? AppColors.textPrimary : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black12,
          width: 1,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: isDark ? Colors.white : AppColors.textPrimary,
          fontSize: radius * 0.9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
