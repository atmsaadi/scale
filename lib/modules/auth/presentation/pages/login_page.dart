import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../routes/route_names.dart';
import '../../../../shared/widgets/auth_layout.dart';
import '../../../../shared/widgets/auth_text_field.dart';
import '../../../../shared/widgets/auth_button.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/validators.dart';
import '../state/auth_state.dart';
import '../state/auth_notifier.dart';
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

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (_formKey.currentState!.validate()) {
      ref.read(authControllerProvider).login(
        _phoneController.text.trim(),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24.0),
          // Large Screen Title
          const Text(
            'Bienvenue',
            style: AppTextStyles.screenTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12.0),
          // Subtitle
          const Text(
            'Laissez notre IA vendre vos produits pendant que vous vous concentrez sur votre business',
            style: AppTextStyles.screenSubtitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36.0),

          // Main Card
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Phone text field
                    AuthTextField(
                      controller: _phoneController,
                      hintText: 'Numéro de téléphone',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: Validators.validatePhone,
                    ),
                    const SizedBox(height: 16.0),

                    // Password text field
                    AuthTextField(
                      controller: _passwordController,
                      hintText: 'Mot de passe',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      validator: Validators.validatePassword,
                    ),
                    const SizedBox(height: 24.0),

                    // Error message display if any
                    if (authState is AuthError) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          authState.message,
                          style: const TextStyle(color: AppColors.error, fontSize: 13.0),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                    ],

                    // Sign In Button
                    AuthButton(
                      text: 'Se connecter',
                      isLoading: isLoading,
                      onPressed: _onLogin,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24.0),

          // Forgot Password Link
          TextButton(
            onPressed: () => context.push(RouteNames.forgotPassword),
            child: const Text(
              'Mot de passe oublié ?',
              style: AppTextStyles.link,
            ),
          ),
          const SizedBox(height: 8.0),

          // Sign Up Navigation
          GestureDetector(
            onTap: () => context.push(RouteNames.register),
            child: RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                style: AppTextStyles.link,
                children: [
                  TextSpan(text: "Vous n'avez pas de compte ? "),
                  TextSpan(
                    text: 'Créer un compte',
                    style: AppTextStyles.linkBold,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
