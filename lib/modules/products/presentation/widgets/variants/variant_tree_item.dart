import 'package:flutter/material.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/shared/widgets/app_text_field.dart';
import '../../../domain/entities/variant_combination.dart';

class VariantTreeItem extends StatefulWidget {
  final VariantCombination variant;
  final String label;
  final Function(VariantCombination) onUpdate;
  final VoidCallback onDelete;

  const VariantTreeItem({
    super.key,
    required this.variant,
    required this.label,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<VariantTreeItem> createState() => _VariantTreeItemState();
}

class _VariantTreeItemState extends State<VariantTreeItem> {
  bool _showDetails = false;
  bool _hasSpecialPrice = false;

  @override
  void initState() {
    super.initState();
    _hasSpecialPrice = widget.variant.priceOverride != null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _showDetails = !_showDetails),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              children: [
                const SizedBox(width: 8),
                const Icon(Icons.subdirectory_arrow_right, size: 16, color: Color(0xFFCBD5E1)),
                const SizedBox(width: 12),
                Text(widget.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const Spacer(),
                _buildStatusDot(),
                const SizedBox(width: 12),
                Text('Stock: ${widget.variant.stock}', style: AppTextStyles.bodySmall),
                const SizedBox(width: 8),
                Icon(_showDetails ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 18, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
        if (_showDetails)
          Padding(
            padding: const EdgeInsets.only(left: 36, right: 12, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Disponible à la vente', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Switch.adaptive(
                      value: widget.variant.isAvailable,
                      activeTrackColor: Colors.black,
                      onChanged: (val) => widget.onUpdate(widget.variant.copyWith(isAvailable: val)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('STOCK', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          AppTextField(
                            hintText: '0',
                            controller: TextEditingController(text: widget.variant.stock.toString()),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => widget.onUpdate(widget.variant.copyWith(stock: int.tryParse(v) ?? 0)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(onPressed: widget.onDelete, icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: _hasSpecialPrice,
                      activeColor: Colors.black,
                      onChanged: (val) {
                        setState(() => _hasSpecialPrice = val ?? false);
                        if (!val!) widget.onUpdate(widget.variant.copyWith(clearPrice: true));
                      },
                    ),
                    const Text('Prix spécial (rare)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
                if (_hasSpecialPrice)
                  AppTextField(
                    hintText: 'Prix différent pour cette taille',
                    controller: TextEditingController(text: widget.variant.priceOverride?.toStringAsFixed(0) ?? ''),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => widget.onUpdate(widget.variant.copyWith(priceOverride: double.tryParse(v))),
                  ),
              ],
            ),
          ),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
      ],
    );
  }

  Widget _buildStatusDot() {
    return Container(
      width: 8, height: 8,
      decoration: BoxDecoration(
        color: widget.variant.isAvailable ? AppColors.success : AppColors.error,
        shape: BoxShape.circle,
      ),
    );
  }
}
