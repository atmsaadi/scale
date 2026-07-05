import 'package:flutter/material.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'help_bottom_sheet.dart';

class ScaleSectionHeader extends StatelessWidget {
  final String title;
  final String? helpDescription;
  final IconData? helpIcon;

  const ScaleSectionHeader({
    super.key,
    required this.title,
    this.helpDescription,
    this.helpIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: AppDimensions.s),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.labelSmall),
          if (helpDescription != null)
            IconButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXXL)),
                  ),
                  builder: (context) => HelpBottomSheet(
                    title: title,
                    description: helpDescription!,
                    icon: helpIcon ?? Icons.help_outline_rounded,
                  ),
                );
              },
              icon: const Icon(Icons.help_outline_rounded, size: 18, color: AppColors.inputIcon),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
