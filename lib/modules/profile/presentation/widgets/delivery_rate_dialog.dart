import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../domain/entities/delivery_rate.dart';
import '../providers/profile_providers.dart';

class DeliveryRateDialog extends ConsumerStatefulWidget {
  final DeliveryRate? rate;
  final String? storeId;

  const DeliveryRateDialog({super.key, this.rate, this.storeId});

  @override
  ConsumerState<DeliveryRateDialog> createState() => _DeliveryRateDialogState();
}

class _DeliveryRateDialogState extends ConsumerState<DeliveryRateDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceController;
  
  String? _selectedWilaya;
  List<String> _selectedCommunes = [];

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(text: widget.rate?.price.toString() ?? '0');
    if (widget.rate != null) {
      _selectedWilaya = widget.rate!.zoneName;
      _selectedCommunes = List.from(widget.rate!.cities);
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState!.validate() && _selectedWilaya != null) {
      final rate = DeliveryRate(
        id: widget.rate?.id ?? const Uuid().v4(),
        storeId: widget.rate?.storeId ?? widget.storeId!,
        zoneName: _selectedWilaya!,
        price: double.tryParse(_priceController.text) ?? 0,
        cities: _selectedCommunes,
      );

      if (widget.rate == null) {
        ref.read(logisticsControllerProvider.notifier).addRate(rate);
      } else {
        ref.read(logisticsControllerProvider.notifier).updateRate(rate);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wilayasAsync = ref.watch(wilayasProvider);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusXL)),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.l),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.rate == null ? 'Ajouter une wilaya' : 'Modifier le tarif',
                  style: AppTextStyles.h2,
                ),
                const SizedBox(height: 24),
                
                const Text('Choisir la Wilaya', style: AppTextStyles.label),
                const SizedBox(height: 8),
                wilayasAsync.when(
                  data: (wilayas) => DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: _selectedWilaya,
                    hint: const Text('Sélectionnez une wilaya'),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusM), borderSide: BorderSide.none),
                    ),
                    items: wilayas.map((w) => DropdownMenuItem(value: w, child: Text(w))).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedWilaya = val;
                        _selectedCommunes = [];
                      });
                    },
                    validator: (v) => v == null ? 'Obligatoire' : null,
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Erreur: $e'),
                ),
                
                const SizedBox(height: 16),
                
                if (_selectedWilaya != null) ...[
                  const Text('Communes (Multi-sélection)', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  ref.watch(communesProvider(_selectedWilaya!)).when(
                    data: (communes) => Wrap(
                      spacing: 8,
                      children: communes.map((c) {
                        final isSelected = _selectedCommunes.contains(c);
                        return FilterChip(
                          label: Text(c, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : Colors.black)),
                          selected: isSelected,
                          selectedColor: Colors.black,
                          checkmarkColor: Colors.white,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedCommunes.add(c);
                              } else {
                                _selectedCommunes.remove(c);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text('Erreur communes: $e'),
                  ),
                  const SizedBox(height: 16),
                ],

                const Text('Prix de livraison (DA)', style: AppTextStyles.label),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _priceController,
                  hintText: 'ex: 400',
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null || v.isEmpty ? 'Obligatoire' : null,
                ),
                
                const SizedBox(height: 32),
                
                AppButton(
                  text: 'Enregistrer',
                  onPressed: _onSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
