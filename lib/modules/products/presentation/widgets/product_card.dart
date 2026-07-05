import 'package:flutter/material.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/shared/widgets/scale_card.dart';
import '../../domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ProductCard({
    super.key,
    required this.product,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.m),
      child: ScaleCard(
        padding: const EdgeInsets.all(AppDimensions.s),
        child: Row(
          children: [
            // Photo (Image harmonisée)
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                image: product.imageUrl != null ? DecorationImage(image: NetworkImage(product.imageUrl!), fit: BoxFit.cover) : null,
              ),
              child: product.imageUrl == null ? const Icon(Icons.image_outlined, color: AppColors.inputIcon, size: 32) : null,
            ),
            const SizedBox(width: AppDimensions.m),
            
            // Contenu (Hiérarchie typographique)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(product.category?.toUpperCase() ?? 'CATÉGORIE', style: AppTextStyles.labelSmall),
                      _buildMenu(),
                    ],
                  ),
                  Text(product.name, style: AppTextStyles.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppDimensions.xxs),
                  _buildStatusBadge(),
                  const SizedBox(height: AppDimensions.s),
                  Text('${product.price.toStringAsFixed(0)} DA', style: AppTextStyles.cardTitle.copyWith(color: AppColors.textPrimary, fontSize: 17)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenu() {
    return MenuAnchor(
      builder: (context, controller, child) {
        return IconButton(
          onPressed: () => controller.isOpen ? controller.close() : controller.open(),
          icon: const Icon(Icons.more_horiz_rounded, color: AppColors.textSecondary, size: 20),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        );
      },
      menuChildren: [
        MenuItemButton(
          onPressed: onEdit,
          leadingIcon: const Icon(Icons.edit_outlined, size: 18),
          child: const Text('Modifier', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        MenuItemButton(
          onPressed: onDelete,
          leadingIcon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
          child: const Text('Supprimer', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    final bool isAvailable = product.isAvailable;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isAvailable ? const Color(0xFFE6F9F1) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      ),
      child: Text(
        isAvailable ? 'Disponible' : 'Rupture',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: isAvailable ? AppColors.success : AppColors.textSecondary,
        ),
      ),
    );
  }
}
