import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import 'scale_brand.dart';

class AuthLayout extends StatelessWidget {
  final Widget child;
  final bool showBackButton;

  const AuthLayout({
    super.key,
    required this.child,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = context.canPop();
    
    return Scaffold(
      body: Stack(
        children: [
          // Background Image with fallback gradient
          Positioned.fill(
            child: Image.asset(
              'assets/images/hero-auth.webp',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFE2F0FD), Color(0xFFF1F7FC)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Scrollable layout content
          SafeArea(
            child: Column(
              children: [
                // Top Custom Navigation Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (showBackButton && canPop)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: 40.0,
                            width: 40.0,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                )
                              ],
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20.0),
                              padding: EdgeInsets.zero,
                              onPressed: () => context.pop(),
                            ),
                          ),
                        ),
                      const Center(
                        child: ScaleBrand(),
                      ),
                    ],
                  ),
                ),
                
                // Form/Layout Content Scrollable
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
