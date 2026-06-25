import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

class ScaleBrand extends StatelessWidget {
  const ScaleBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Scale',
      style: AppTextStyles.brandTitle,
      textAlign: TextAlign.center,
    );
  }
}
