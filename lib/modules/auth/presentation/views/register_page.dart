import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/shared/widgets/auth_layout.dart';
import 'package:scale/shared/widgets/scale_button.dart';
import 'package:scale/shared/widgets/scale_text_field.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../controllers/auth_controller.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _storeNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _storeNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRegister() async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Les mots de passe ne correspondent pas')),
        );
        return;
      }

      final names = _nameController.text.trim().split(' ');
      final firstname = names.first;
      final lastname = names.length > 1 ? names.sublist(1).join(' ') : '';

      await ref.read(authControllerProvider).register(
            phone: _phoneController.text.trim(),
            password: _passwordController.text,
            firstname: firstname,
            lastname: lastname,
            storeName: _storeNameController.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AuthLoading;

    return AuthLayout(
      showBackButton: true,
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Title Section
          const Text(
            'Rejoignez-nous',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Créez votre compte en quelques instants.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 40),

          // Register Card
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(44),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  ScaleTextField(
                    label: 'Nom & Prénom',
                    hintText: 'Jean Dupont',
                    controller: _nameController,
                    prefixIcon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 20),
                  ScaleTextField(
                    label: 'Numéro de téléphone',
                    hintText: '+33 6 12 34 56 78',
                    controller: _phoneController,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  ScaleTextField(
                    label: 'Nom du commerce',
                    hintText: 'Mon Super Restaurant',
                    controller: _storeNameController,
                    prefixIcon: Icons.storefront_outlined,
                  ),
                  const SizedBox(height: 20),
                  ScaleTextField(
                    label: 'Mot de passe',
                    hintText: '••••••••',
                    controller: _passwordController,
                    prefixIcon: Icons.lock_outline_rounded,
                    isPassword: true,
                  ),
                  const SizedBox(height: 20),
                  ScaleTextField(
                    label: 'Confirmer votre mot de passe',
                    hintText: '••••••••',
                    controller: _confirmPasswordController,
                    prefixIcon: Icons.history_rounded,
                    isPassword: true,
                  ),
                  const SizedBox(height: 32),
                  ScaleButton(
                    text: 'Créer mon compte',
                    showArrow: true,
                    onPressed: _onRegister,
                    isLoading: isLoading,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
          
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text.rich(
              TextSpan(
                text: 'En créant un compte, vous acceptez nos ',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(
                    text: 'Conditions',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  TextSpan(text: ' et '),
                  TextSpan(
                    text: 'Confidentialité',
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  TextSpan(text: '.'),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
