import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/shared/widgets/auth_layout.dart';
import 'package:scale/shared/widgets/scale_button.dart';
import 'package:scale/shared/widgets/scale_text_field.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Un code d\'accès temporaire a été envoyé sur WhatsApp.'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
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
          const SizedBox(height: 40),
          // Forgot Password Card
          Container(
            padding: const EdgeInsets.all(32),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon in box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.history_rounded, color: AppColors.textPrimary, size: 24),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Mot de passe oublié ?',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Saisissez votre numéro de téléphone pour recevoir un code d\'accès temporaire.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF64748B),
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ScaleTextField(
                    label: '',
                    hintText: '+33 6 12 34 56 78',
                    controller: _phoneController,
                    prefixIcon: Icons.smartphone_rounded,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 24),
                  ScaleButton(
                    text: 'Recevoir le code',
                    showArrow: true,
                    onPressed: _onReceiveCode,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 32),
                  
                  // WhatsApp Info Box
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF25D366), size: 24),
                        SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Vous recevrez votre code de réinitialisation directement sur WhatsApp.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF64748B),
                              height: 1.4,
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
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
