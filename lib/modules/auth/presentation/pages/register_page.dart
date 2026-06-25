import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/auth_layout.dart';
import '../../../../shared/widgets/auth_text_field.dart';
import '../../../../shared/widgets/auth_button.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/validators/validators.dart';
import '../state/auth_state.dart';
import '../state/auth_notifier.dart';
import '../controllers/auth_controller.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _storeNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _storeNameController.dispose();
    _locationController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onRegister() {
    if (_formKey.currentState!.validate()) {
      // Split full name into firstname and lastname
      final nameParts = _fullNameController.text.trim().split(' ');
      final firstname = nameParts.isNotEmpty ? nameParts.first : '';
      final lastname = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'ScaleUser';

      ref.read(authControllerProvider).register(
        firstname: firstname,
        lastname: lastname,
        phone: _phoneController.text.trim(),
        storeName: _storeNameController.text.trim(),
        address: _locationController.text.trim().isNotEmpty ? _locationController.text.trim() : null,
        password: _passwordController.text,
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16.0),
          // Screen Title
          const Text(
            'Rejoignez-nous',
            style: AppTextStyles.screenTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8.0),
          // Subtitle
          const Text(
            'Créez votre compte en quelques instants.',
            style: AppTextStyles.screenSubtitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28.0),

          // Card Container
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Name Field
                    const Text('Prénom & Nom', style: AppTextStyles.label),
                    const SizedBox(height: 8.0),
                    AuthTextField(
                      controller: _fullNameController,
                      hintText: 'Jean Dupont',
                      prefixIcon: Icons.person_outline,
                      validator: (val) => Validators.validateRequired(val, 'Prénom & Nom'),
                    ),
                    const SizedBox(height: 16.0),

                    // Phone Field
                    const Text('Numéro de téléphone', style: AppTextStyles.label),
                    const SizedBox(height: 8.0),
                    AuthTextField(
                      controller: _phoneController,
                      hintText: '+33 6 12 34 56 78',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: Validators.validatePhone,
                    ),
                    const SizedBox(height: 16.0),

                    // Store Name Field
                    const Text('Nom du commerce', style: AppTextStyles.label),
                    const SizedBox(height: 8.0),
                    AuthTextField(
                      controller: _storeNameController,
                      hintText: 'Mon Super Restaurant',
                      prefixIcon: Icons.storefront_outlined,
                      validator: (val) => Validators.validateRequired(val, 'Nom du commerce'),
                    ),
                    const SizedBox(height: 16.0),

                    // Location Maps Field
                    const Text('Localisation Maps', style: AppTextStyles.label),
                    const SizedBox(height: 8.0),
                    AuthTextField(
                      controller: _locationController,
                      hintText: '123 Rue de la Paix, Paris',
                      prefixIcon: Icons.location_on_outlined,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.my_location_outlined, color: AppColors.textPrimary, size: 20.0),
                        onPressed: () {
                          // Simulate grabbing location
                          _locationController.text = 'Location GPS actuelle';
                        },
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Password Field
                    const Text('Mot de passe', style: AppTextStyles.label),
                    const SizedBox(height: 8.0),
                    AuthTextField(
                      controller: _passwordController,
                      hintText: '******',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      validator: Validators.validatePassword,
                    ),
                    const SizedBox(height: 16.0),

                    // Password Confirmation Field
                    const Text('Confirmation du mot de passe', style: AppTextStyles.label),
                    const SizedBox(height: 8.0),
                    AuthTextField(
                      controller: _confirmPasswordController,
                      hintText: '******',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      validator: (val) => Validators.validateConfirmPassword(val, _passwordController.text),
                    ),
                    const SizedBox(height: 24.0),

                    // Display errors if any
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

                    // Sign Up Button
                    AuthButton(
                      text: 'Créer mon compte',
                      showArrow: true,
                      isLoading: isLoading,
                      onPressed: _onRegister,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24.0),

          // Bottom Terms Disclaimer
          const Text(
            'En créant un compte, vous acceptez nos\nConditions et Confidentialité.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.0,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24.0),
        ],
      ),
    );
  }
}
