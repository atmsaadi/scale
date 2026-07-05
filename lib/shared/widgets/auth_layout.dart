import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scale/core/theme/app_colors.dart';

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
    final size = MediaQuery.sizeOf(context);
    final screenWidth = size.width;
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header: Back Button or Scale Logo
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (showBackButton && canPop)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () => context.pop(),
                          borderRadius: BorderRadius.circular(100),
                          child: Container(
                            height: 40,
                            width: 40,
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
                            child: const Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 20),
                          ),
                        ),
                      ),
                    
                    // "Scale" title - centered if back button is shown, otherwise top-left
                    Align(
                      alignment: (showBackButton && canPop) ? Alignment.center : Alignment.centerLeft,
                      child: const Text(
                        'Scale',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Layout Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.08,
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
