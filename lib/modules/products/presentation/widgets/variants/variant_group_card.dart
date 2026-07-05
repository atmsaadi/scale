import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/shared/widgets/app_text_field.dart';
import '../../../domain/entities/variant_group.dart';
import 'variant_tree_item.dart';

class VariantGroupCard extends StatefulWidget {
  final VariantGroup group;
  final double productPrice;
  final Function(VariantGroup) onUpdate;
  final VoidCallback onDelete;
  final Function(int) onUpdateStock;

  const VariantGroupCard({
    super.key,
    required this.group,
    required this.productPrice,
    required this.onUpdate,
    required this.onDelete,
    required this.onUpdateStock,
  });

  @override
  State<VariantGroupCard> createState() => _VariantGroupCardState();
}

class _VariantGroupCardState extends State<VariantGroupCard> {
  bool _useDefaultPhotos = true;
  bool _hasDifferentPrice = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _useDefaultPhotos = widget.group.images.isEmpty;
    _hasDifferentPrice = widget.group.priceOverride != null;
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      widget.onUpdate(widget.group.copyWith(
        images: [...widget.group.images, File(image.path)],
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final int totalStock = widget.group.variants.fold(0, (sum, v) => sum + v.stock);

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.m),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.inputBorder.withValues(alpha: 0.5)),
      ),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
        collapsedShape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.style_outlined, color: AppColors.textSecondary, size: 24),
        ),
        title: Text(widget.group.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        subtitle: Text(
          '${widget.group.variants.length} tailles • $totalStock articles',
          style: AppTextStyles.bodySmall.copyWith(fontSize: 12),
        ),
        children: [
          const Divider(height: 1, color: Color(0xFFF1F5F9), indent: 20, endIndent: 20),
          
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SECTION PHOTOS DU GROUPE
                const Text('PHOTOS DU GROUPE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox(
                      value: _useDefaultPhotos,
                      activeColor: Colors.black,
                      onChanged: (val) {
                        setState(() {
                          _useDefaultPhotos = val ?? true;
                          if (_useDefaultPhotos) widget.onUpdate(widget.group.copyWith(images: []));
                        });
                      },
                    ),
                    const Text('Utiliser les photos du produit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
                if (!_useDefaultPhotos) ...[
                  const SizedBox(height: 12),
                  const Text('Ces photos seront affichées lorsque le client choisira cette couleur.', 
                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.4)),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 60, height: 60,
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.inputBorder)),
                            child: const Icon(Icons.add_a_photo_outlined, size: 20, color: AppColors.textSecondary),
                          ),
                        ),
                        ...widget.group.images.map((img) => Container(
                          margin: const EdgeInsets.only(left: 8),
                          width: 60, height: 60,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), image: DecorationImage(image: FileImage(img), fit: BoxFit.cover)),
                        )),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // SECTION PRIX DU GROUPE
                const Text('PRIX DU GROUPE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox(
                      value: !_hasDifferentPrice,
                      activeColor: Colors.black,
                      onChanged: (val) {
                        setState(() => _hasDifferentPrice = !(val ?? true));
                        if (val!) widget.onUpdate(widget.group.copyWith(clearPrice: true));
                      },
                    ),
                    const Text('Utiliser le prix du produit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
                if (_hasDifferentPrice) ...[
                  const SizedBox(height: 12),
                  AppTextField(
                    hintText: 'Entrer un prix différent pour ce groupe',
                    controller: TextEditingController(text: widget.group.priceOverride?.toStringAsFixed(0) ?? ''),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => widget.onUpdate(widget.group.copyWith(priceOverride: double.tryParse(v))),
                  ),
                ],

                const SizedBox(height: 24),

                // SECTION STOCK RAPIDE
                Row(
                  children: [
                    const Icon(Icons.bolt, size: 16, color: Colors.amber),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Quantité rapide (toutes les tailles)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                    ),
                    SizedBox(
                      width: 60,
                      height: 36,
                      child: AppTextField(
                        hintText: '0',
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        onChanged: (v) {
                          final s = int.tryParse(v);
                          if (s != null) widget.onUpdateStock(s);
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // LISTE DES VARIANTES
                const Text('TAILLES DISPONIBLES DANS CE GROUPE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 0.5)),
                const SizedBox(height: 12),
                Column(
                  children: widget.group.variants.map((v) => VariantTreeItem(
                    variant: v,
                    label: v.title,
                    onUpdate: (updatedV) {
                      widget.onUpdate(widget.group.copyWith(
                        variants: widget.group.variants.map((item) => item.id == updatedV.id ? updatedV : item).toList(),
                      ));
                    },
                    onDelete: () {
                      widget.onUpdate(widget.group.copyWith(
                        variants: widget.group.variants.where((item) => item.id != v.id).toList(),
                      ));
                    },
                  )).toList(),
                ),

                const SizedBox(height: 16),
                Center(
                  child: TextButton.icon(
                    onPressed: widget.onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Supprimer ce groupe', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
