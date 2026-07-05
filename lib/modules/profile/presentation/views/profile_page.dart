import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/shared/widgets/scale_app_bar.dart';
import 'package:scale/shared/widgets/scale_bottom_nav_bar.dart';
import 'package:scale/shared/widgets/scale_button.dart';
import 'package:scale/shared/widgets/scale_text_field.dart';
import 'package:scale/shared/widgets/scale_card.dart';
import 'package:scale/shared/widgets/scale_section_header.dart';
import '../providers/profile_providers.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _storeNameController;
  
  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _phoneController = TextEditingController();
    _storeNameController = TextEditingController();
    _initForm();
  }

  void _initForm() {
    final profile = ref.read(profileControllerProvider).value;
    final store = ref.read(storeSettingsControllerProvider).value;
    if (profile != null && store != null) {
      _fullNameController.text = "${profile.firstname} ${profile.lastname}";
      _phoneController.text = profile.phone;
      _storeNameController.text = store.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileControllerProvider);
    final formState = ref.watch(profileFormControllerProvider);
    final formNotifier = ref.read(profileFormControllerProvider.notifier);

    return Scaffold(
      appBar: const ScaleAppBar(showBackButton: true, title: 'Mon Profil'),
      body: profileAsync.when(
        data: (profile) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScaleSectionHeader(title: 'INFORMATIONS PERSONNELLES'),
              ScaleCard(
                child: Column(
                  children: [
                    ScaleTextField(
                      label: 'NOM ET PRÉNOM',
                      hintText: 'Jean Dupont',
                      controller: _fullNameController,
                      onChanged: (val) {
                        final parts = val.split(' ');
                        formNotifier.updateFirstname(parts.first);
                        if (parts.length > 1) formNotifier.updateLastname(parts.sublist(1).join(' '));
                      },
                    ),
                    const SizedBox(height: AppDimensions.l),
                    ScaleTextField(
                      label: 'NUMÉRO DE TÉLÉPHONE',
                      hintText: '+213 550 00 00 00',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      onChanged: formNotifier.updatePhone,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.l),
              const ScaleSectionHeader(title: 'MA BOUTIQUE'),
              ScaleCard(
                child: Column(
                  children: [
                    ScaleTextField(
                      label: 'NOM DE LA BOUTIQUE',
                      hintText: 'Ma Boutique Scale',
                      controller: _storeNameController,
                      onChanged: formNotifier.updateStoreName,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.xl),
              ScaleButton(
                text: 'Enregistrer les modifications',
                isLoading: profileAsync.isLoading,
                onPressed: formState.hasChanges ? () async {
                  // Sauvegarde
                } : null,
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
      ),
      bottomNavigationBar: const ScaleBottomNavBar(currentIndex: 0),
    );
  }
}
