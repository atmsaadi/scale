import 'package:flutter/material.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/shared/widgets/app_button.dart';
import '../../../domain/entities/attribute.dart';

class CreateVariantBottomSheet extends StatefulWidget {
  final List<ProductAttribute> attributes;

  const CreateVariantBottomSheet({super.key, required this.attributes});

  @override
  State<CreateVariantBottomSheet> createState() => _CreateVariantBottomSheetState();
}

class _CreateVariantBottomSheetState extends State<CreateVariantBottomSheet> {
  String? _selectedPrimaryValue;
  final Map<String, List<String>> _otherSelections = {};

  @override
  void initState() {
    super.initState();
    if (widget.attributes.length > 1) {
      for (int i = 1; i < widget.attributes.length; i++) {
        _otherSelections[widget.attributes[i].name] = [];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.attributes.isEmpty) return const SizedBox.shrink();
    final primaryAttr = widget.attributes.first;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: AppDimensions.l, right: AppDimensions.l, top: AppDimensions.l,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Ajouter un modèle', style: AppTextStyles.h2),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 32),
          
          Text('1. CHOISIR ${primaryAttr.name.toUpperCase()}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.textSecondary, letterSpacing: 1)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: primaryAttr.values.map((v) => ChoiceChip(
              label: Text(v),
              selected: _selectedPrimaryValue == v,
              onSelected: (s) => setState(() => _selectedPrimaryValue = s ? v : null),
              selectedColor: Colors.black,
              labelStyle: TextStyle(color: _selectedPrimaryValue == v ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
            )).toList(),
          ),

          if (_selectedPrimaryValue != null && widget.attributes.length > 1) ...[
            const SizedBox(height: 32),
            ...widget.attributes.sublist(1).map((attr) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('2. CHOISIR ${attr.name.toUpperCase()}(S)', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.textSecondary, letterSpacing: 1)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: attr.values.map((v) {
                    final isSelected = _otherSelections[attr.name]?.contains(v) ?? false;
                    return FilterChip(
                      label: Text(v),
                      selected: isSelected,
                      onSelected: (s) {
                        setState(() {
                          if (s) {
                            _otherSelections[attr.name]!.add(v);
                          } else {
                            _otherSelections[attr.name]!.remove(v);
                          }
                        });
                      },
                      selectedColor: Colors.black,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
              ],
            )),
          ],

          const SizedBox(height: 16),
          AppButton(
            text: 'Ajouter au catalogue',
            onPressed: (_selectedPrimaryValue != null && (_otherSelections.isEmpty || _otherSelections.values.every((l) => l.isNotEmpty)))
                ? () => Navigator.pop(context, { 'primary': _selectedPrimaryValue, 'others': _otherSelections })
                : null,
          ),
        ],
      ),
    );
  }
}
