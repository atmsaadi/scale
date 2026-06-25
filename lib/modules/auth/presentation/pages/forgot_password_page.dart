import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/auth_layout.dart';
import '../../../../shared/widgets/auth_text_field.dart';
import '../../../../shared/widgets/auth_button.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/validators.dart';
import '../state/auth_state.dart';
import '../state/auth_notifier.dart';
import '../controllers/auth_controller.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _onReceiveCode() {
    if (_formKey.currentState!.validate()) {
      ref.read(authControllerProvider).resetPassword(_phoneController.text.trim());
      // Show confirmation dialog or info
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Un code d\'accès temporaire a été envoyé sur WhatsApp.'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop(); // Go back to login
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AuthLoading;

    return AuthLayout(
      showBackButton: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24.0),
          // Forgot Password Card Container
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Left Icon in Circle
                    Container(
                      height: 48.0,
                      width: 48.0,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F5F9), // Very light gray-blue
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.history, // Material backup/history icon
                        color: AppColors.textPrimary,
                        size: 24.0,
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Title
                    const Text(
                      'Mot de passe oublié ?',
                      style: AppTextStyles.cardTitle,
                    ),
                    const SizedBox(height: 8.0),

                    // Subtitle description
                    const Text(
                      'Saisissez votre numéro de téléphone pour recevoir un code d\'accès temporaire.',
                      style: AppTextStyles.cardSubtitle,
                    ),
                    const SizedBox(height: 28.0),

                    // Phone input field (smartphone icon as in mockup)
                    AuthTextField(
                      controller: _phoneController,
                      hintText: '+33 6 12 34 56 78',
                      prefixIcon: Icons.phone_iphone, // Smartphone icon as in mockup
                      keyboardType: TextInputType.phone,
                      validator: Validators.validatePhone,
                    ),
                    const SizedBox(height: 20.0),

                    // Action Button
                    AuthButton(
                      text: 'Recevoir le code',
                      showArrow: true,
                      isLoading: isLoading,
                      onPressed: _onReceiveCode,
                    ),
                    const SizedBox(height: 24.0),

                    // WhatsApp Info Banner inside the card
                    Container(
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: AppColors.whatsappGreen.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(20.0),
                        border: Border.all(
                          color: AppColors.whatsappGreen.withValues(alpha: 0.15),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Custom WhatsApp green icon wrapper
                          Container(
                            padding: const EdgeInsets.all(6.0),
                            decoration: const BoxDecoration(
                              color: AppColors.whatsappGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chat_bubble,
                              color: Colors.white,
                              size: 14.0,
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          const Expanded(
                            child: Text(
                              'Vous recevrez votre code de réinitialisation directement sur WhatsApp.',
                              style: TextStyle(
                                fontSize: 13.0,
                                height: 1.4,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
