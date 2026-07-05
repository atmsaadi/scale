import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/routes/route_names.dart';
import 'package:scale/shared/widgets/auth_layout.dart';
import 'package:scale/shared/widgets/scale_button.dart';
import 'package:scale/shared/widgets/scale_text_field.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final String _selectedCountryCode = '+213';

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() async {
    if (_formKey.currentState!.validate()) {
      final fullPhone = '$_selectedCountryCode${_phoneController.text.trim()}';
      await ref.read(authControllerProvider).login(
            fullPhone,
            _passwordController.text,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AuthLoading;

    return AuthLayout(
      showBackButton: false,
      child: Column(
        children: [
          const SizedBox(height: 60),
          // Title Section
          const Text(
            'Bienvenue',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Laissez notre IA vendre vos produits pendant que vous vous concentrez sur votre business',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF64748B),
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 48),

          // Login Card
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
                    label: '',
                    hintText: 'Numéro de téléphone',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    prefixIconWidget: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 16),
                        const Icon(Icons.phone_outlined, size: 22, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 12),
                        const Text(
                          '+213',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Container(
                          height: 24,
                          width: 1,
                          color: const Color(0xFFE2E8F0),
                        ),
                        const SizedBox(width: 14),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ScaleTextField(
                    label: '',
                    hintText: 'Mot de passe',
                    controller: _passwordController,
                    prefixIcon: Icons.lock_outline_rounded,
                    isPassword: true,
                  ),
                  const SizedBox(height: 32),
                  ScaleButton(
                    text: 'Se connecter',
                    onPressed: _onLogin,
                    isLoading: isLoading,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 48),
          
          // Bottom Links
          TextButton(
            onPressed: () => context.push(RouteNames.forgotPassword),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF64748B),
            ),
            child: const Text(
              'Mot de passe oublié ?',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          
          const SizedBox(height: 8),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Vous n'avez pas de compte ? ",
                style: TextStyle(
                  color: Color(0xFF64748B), 
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              InkWell(
                onTap: () => context.push(RouteNames.register),
                child: const Text(
                  'Créer un compte',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
