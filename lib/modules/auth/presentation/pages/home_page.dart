import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/profile_avatar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../state/auth_state.dart';
import '../state/auth_notifier.dart';
import '../controllers/auth_controller.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _showProfileMenu = false;
  int _currentTab = 0;

  void _onLogout() {
    setState(() {
      _showProfileMenu = false;
    });
    ref.read(authControllerProvider).logout();
  }

  void _onProfileMenuToggle() {
    setState(() {
      _showProfileMenu = !_showProfileMenu;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    
    // Retrieve logged-in user details, with fallback
    String userName = 'Alex Mercer';
    if (authState is Authenticated) {
      userName = authState.user.fullName;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // Light grey background as in mockup
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Scale',
          style: AppTextStyles.brandTitle,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ProfileAvatar(
              name: userName,
              radius: 18.0,
              isDark: true, // Black circle as in mockup
              onTap: _onProfileMenuToggle,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main tab content
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 64.0,
                      color: AppColors.textSecondary.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16.0),
                    const Text(
                      'Commercial IA actif',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    const Text(
                      'Prêt à convertir vos messages WhatsApp en ventes.',
                      style: AppTextStyles.screenSubtitle,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Menu Dropdown overlay
          if (_showProfileMenu) ...[
            // Dismiss background detector
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  setState(() {
                    _showProfileMenu = false;
                  });
                },
                child: Container(
                  color: Colors.transparent,
                ),
              ),
            ),
            
            // Popover panel (exactly matches Deconnexion mockup layout)
            Positioned(
              top: 10,
              right: 16,
              child: Material(
                elevation: 12.0,
                shadowColor: Colors.black.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24.0),
                color: Colors.white,
                child: Container(
                  width: 250.0,
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // User Identity Block
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Row(
                          children: [
                            ProfileAvatar(
                              name: userName,
                              radius: 20.0,
                              isDark: false, // Light gray circle as in mockup dropdown
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: Text(
                                userName,
                                style: const TextStyle(
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const Divider(height: 1.0, color: Color(0xFFF1F5F9)),

                      // Mon Profil Option
                      _buildMenuOption(
                        icon: Icons.person_outline_rounded,
                        text: 'Mon profil',
                        onTap: () {
                          setState(() {
                            _showProfileMenu = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Accès au profil commercial.')),
                          );
                        },
                      ),

                      // A propos Option
                      _buildMenuOption(
                        icon: Icons.info_outline_rounded,
                        text: 'A propos',
                        onTap: () {
                          setState(() {
                            _showProfileMenu = false;
                          });
                          showAboutDialog(
                            context: context,
                            applicationName: 'Scale',
                            applicationVersion: '1.0.0',
                            applicationIcon: const ProfileAvatar(name: 'Scale', radius: 18.0),
                            children: const [
                              Text('Commercial IA WhatsApp SaaS pour commerçants.'),
                            ],
                          );
                        },
                      ),

                      const Divider(height: 1.0, color: Color(0xFFF1F5F9)),

                      // Déconnexion Option
                      _buildMenuOption(
                        icon: Icons.logout_rounded,
                        text: 'Déconnexion',
                        textColor: AppColors.error,
                        iconColor: AppColors.error,
                        onTap: _onLogout,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (index) {
          setState(() {
            _currentTab = index;
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary.withValues(alpha: 0.7),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.0),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12.0),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2_rounded),
            label: 'Produits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag_rounded),
            label: 'Commandes',
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color textColor = AppColors.textPrimary,
    Color iconColor = AppColors.textSecondary,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Icon(icon, size: 20.0, color: iconColor),
            const SizedBox(width: 12.0),
            Text(
              text,
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: textColor == AppColors.error ? FontWeight.w700 : FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
