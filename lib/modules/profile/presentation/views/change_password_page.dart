import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/validators/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../providers/profile_providers.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        await ref.read(profileRepositoryProvider).changePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mot de passe mis à jour avec succès')),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le mot de passe', style: AppTextStyles.h2),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Assurez la sécurité de votre compte en utilisant un mot de passe complexe.',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: 32),
              
              const Text('Mot de passe actuel', style: AppTextStyles.label),
              const SizedBox(height: 8),
              AppTextField(
                controller: _currentPasswordController,
                hintText: '********',
                isPassword: true,
                validator: (v) => Validators.validateRequired(v, 'Mot de passe actuel'),
              ),
              
              const SizedBox(height: 24),
              
              const Text('Nouveau mot de passe', style: AppTextStyles.label),
              const SizedBox(height: 8),
              AppTextField(
                controller: _newPasswordController,
                hintText: '********',
                isPassword: true,
                validator: Validators.validatePassword,
              ),
              
              const SizedBox(height: 24),
              
              const Text('Confirmer le nouveau mot de passe', style: AppTextStyles.label),
              const SizedBox(height: 8),
              AppTextField(
                controller: _confirmPasswordController,
                hintText: '********',
                isPassword: true,
                validator: (v) => Validators.validateConfirmPassword(v, _newPasswordController.text),
              ),
              
              const SizedBox(height: 48),
              
              AppButton(
                text: 'Enregistrer le nouveau mot de passe',
                isLoading: _isLoading,
                onPressed: _onSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
