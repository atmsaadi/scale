import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/scale_bottom_nav_bar.dart';
import '../../../../shared/widgets/scale_app_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../providers/order_providers.dart';
import '../widgets/order_card.dart';

class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersControllerProvider);
    final filteredOrders = ref.watch(filteredOrdersProvider);

    return Scaffold(
      appBar: const ScaleAppBar(showBackButton: false),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Info
            Padding(
              padding: const EdgeInsets.fromLTRB(AppDimensions.l, AppDimensions.m, AppDimensions.l, AppDimensions.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Commandes', style: AppTextStyles.screenTitle),
                  const SizedBox(height: AppDimensions.xs),
                  const Text(
                    'Retrouvez toutes les commandes générées par votre Commercial IA.',
                    style: AppTextStyles.screenSubtitle,
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.l),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => ref.read(ordersSearchProvider.notifier).state = val,
                decoration: InputDecoration(
                  hintText: 'Rechercher une commande...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: AppColors.inputBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: AppDimensions.m),
                ),
              ),
            ),

            const SizedBox(height: AppDimensions.l),

            // Filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.l),
              child: Row(
                children: [
                  _buildFilterChip('Toutes'),
                  _buildFilterChip('En attente'),
                  _buildFilterChip('Confirmées'),
                  _buildFilterChip('Livrées'),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.m),

            // Orders List
            Expanded(
              child: ordersAsync.when(
                data: (_) => filteredOrders.isEmpty 
                  ? const _EmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.l),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        return OrderCard(
                          order: filteredOrders[index],
                          onTap: () {
                            context.push('/orders/${filteredOrders[index].id}');
                          },
                        );
                      },
                    ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Erreur: $e')),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const ScaleBottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildFilterChip(String label) {
    final activeFilter = ref.watch(ordersFilterProvider);
    final isSelected = activeFilter == label;

    return Padding(
      padding: const EdgeInsets.only(right: AppDimensions.s),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          ref.read(ordersFilterProvider.notifier).state = label;
        },
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.inputBorder),
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.textSecondary.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          const Text('Aucune commande trouvée', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
