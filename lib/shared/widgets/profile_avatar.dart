import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ProfileAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final VoidCallback? onTap;
  final bool isDark;

  const ProfileAvatar({
    super.key,
    required this.name,
    this.radius = 20.0,
    this.onTap,
    this.isDark = true,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name.trim()[0].toUpperCase() : 'S';
    
    final backgroundColor = isDark 
        ? AppColors.primary 
        : const Color(0xFFE2E8F0); // Light gray for light theme avatar
        
    final textColor = isDark 
        ? AppColors.onPrimary 
        : AppColors.textPrimary;

    final avatar = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: radius * 0.9,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: avatar,
      );
    }
    
    return avatar;
  }
}
