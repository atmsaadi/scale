import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/scale_bottom_nav_bar.dart';
import '../../../../shared/widgets/scale_app_bar.dart';
import '../providers/profile_providers.dart';
import '../widgets/delivery_rate_dialog.dart';

class DeliverySettingsPage extends ConsumerStatefulWidget {
  const DeliverySettingsPage({super.key});

  @override
  ConsumerState<DeliverySettingsPage> createState() => _DeliverySettingsPageState();
}

class _DeliverySettingsPageState extends ConsumerState<DeliverySettingsPage> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final store = ref.read(storeSettingsControllerProvider).value;
      if (store != null) {
        _notesController.text = store.deliveryNotes ?? '';
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storeAsync = ref.watch(storeSettingsControllerProvider);
    final logisticsAsync = ref.watch(logisticsControllerProvider);
    final formState = ref.watch(profileFormControllerProvider);
    final formNotifier = ref.read(profileFormControllerProvider.notifier);

    final isLoading = storeAsync.isLoading || logisticsAsync.isLoading;

    return Scaffold(
      appBar: const ScaleAppBar(showBackButton: true, title: 'Livraison'),
      body: storeAsync.when(
        data: (store) => SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Configurez les wilayas desservies et leurs frais de livraison.',
                style: AppTextStyles.screenSubtitle,
              ),
              const SizedBox(height: 32),

              // 1. ACTIVATION LIVRAISON
              _buildSettingsSection(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Livraison', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(
                            'Activez la livraison pour permettre à vos clients de se faire livrer.',
                            style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: formState.isDeliveryEnabled,
                      activeTrackColor: Colors.black,
                      onChanged: (val) => formNotifier.updateDeliveryEnabled(val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 2. WILAYAS DESSERVIES
              _buildSettingsSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Wilayas desservies', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(
                      'Ajoutez uniquement les wilayas dans lesquelles vous effectuez des livraisons.',
                      style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    logisticsAsync.when(
                      data: (rates) => Column(
                        children: [
                          ...rates.map((rate) => _buildRateItem(rate)),
                          const SizedBox(height: 8),
                          _buildDashedButton('+ Ajouter une wilaya', () {
                            showDialog(
                              context: context,
                              builder: (context) => DeliveryRateDialog(storeId: store.id),
                            );
                          }),
                        ],
                      ),
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Text('Erreur: $e'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 3. LIVRAISON GRATUITE
              _buildSettingsSection(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Livraison gratuite', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(
                            'Offrez les frais de livraison à partir d\'un certain montant.',
                            style: AppTextStyles.bodySmall.copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: formState.isFreeDeliveryEnabled,
                      activeTrackColor: Colors.black,
                      onChanged: (val) => formNotifier.updateFreeDeliveryEnabled(val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 4. INFORMATIONS DE LIVRAISON
              _buildSettingsSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Informations de livraison', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    const Text(
                      'NOTES POUR LES CLIENTS',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: _notesController,
                      hintText: 'Ex: Livraison sous 24 à 48 heures...',
                      maxLines: 4,
                      onChanged: (val) => formNotifier.updateDeliveryNotes(val),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // BOUTON ENREGISTRER
              AppButton(
                text: 'Enregistrer les paramètres',
                isLoading: isLoading,
                onPressed: formState.hasChanges ? () async {
                  final profile = ref.read(profileControllerProvider).value!;
                  try {
                    await ref.read(profileServiceProvider).saveChanges(
                      initialProfile: profile,
                      initialStore: store,
                      formState: formState,
                    );
                    ref.invalidate(storeSettingsControllerProvider);
                    formNotifier.resetChanges();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Paramètres de livraison enregistrés')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erreur: $e')),
                      );
                    }
                  }
                } : null,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
      bottomNavigationBar: const ScaleBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildSettingsSection({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }

  Widget _buildRateItem(dynamic rate) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${rate.zoneName} (${rate.price} DA)", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(rate.cities.join(', '), style: AppTextStyles.bodySmall.copyWith(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => DeliveryRateDialog(rate: rate),
              );
            }, 
            icon: const Icon(Icons.edit_outlined, size: 18)
          ),
          IconButton(
            onPressed: () => ref.read(logisticsControllerProvider.notifier).deleteRate(rate.id), 
            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error)
          ),
        ],
      ),
    );
  }

  Widget _buildDashedButton(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add, size: 18),
            const SizedBox(width: 8),
            Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
