import 'package:flutter/material.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/shared/widgets/app_button.dart';
import 'package:scale/shared/widgets/app_text_field.dart';

class VariantBottomSheet extends StatefulWidget {
  const VariantBottomSheet({super.key});

  @override
  State<VariantBottomSheet> createState() => _VariantBottomSheetState();
}

class _VariantBottomSheetState extends State<VariantBottomSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();
  final List<String> _values = [];

  void _addValue() {
    final val = _valueController.text.trim();
    if (val.isNotEmpty && !_values.contains(val)) {
      setState(() {
        _values.add(val);
        _valueController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppDimensions.l,
        right: AppDimensions.l,
        top: AppDimensions.l,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Nouvel attribut', style: AppTextStyles.h2),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 24),
          const Text('NOM DE L\'ATTRIBUT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          AppTextField(controller: _nameController, hintText: 'Ex: Couleur, Pointure...'),
          const SizedBox(height: 24),
          const Text('VALEURS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _valueController,
                  hintText: 'Ex: Rouge, 42...',
                  onChanged: (v) { if (v.endsWith(',') || v.endsWith(' ')) _addValue(); },
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filled(
                onPressed: _addValue,
                icon: const Icon(Icons.add, color: Colors.white),
                style: IconButton.styleFrom(backgroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _values.map((v) => Chip(
              label: Text(v, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              deleteIcon: const Icon(Icons.close, size: 14),
              onDeleted: () => setState(() => _values.remove(v)),
              backgroundColor: AppColors.inputBackground,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            )).toList(),
          ),
          const SizedBox(height: 32),
          AppButton(
            text: 'Enregistrer l\'attribut',
            onPressed: _nameController.text.isNotEmpty && _values.isNotEmpty
                ? () => Navigator.pop(context, {'name': _nameController.text, 'values': _values})
                : null,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
