import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class ScaleBrand extends StatelessWidget {
  final double fontSize;
  const ScaleBrand({super.key, this.fontSize = 22});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Scale',
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        color: AppColors.textPrimary,
        letterSpacing: -0.8,
      ),
    );
  }
}
