import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/routes/route_names.dart';
import 'package:scale/shared/widgets/scale_bottom_nav_bar.dart';
import 'package:scale/shared/widgets/scale_app_bar.dart';
import 'package:scale/shared/widgets/scale_button.dart';
import '../providers/product_providers.dart';
import '../widgets/product_card.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsControllerProvider);
    final filteredProducts = ref.watch(filteredProductsProvider);

    return Scaffold(
      appBar: const ScaleAppBar(showBackButton: false),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Info
            Padding(
              padding: const EdgeInsets.fromLTRB(AppDimensions.l, AppDimensions.m, AppDimensions.l, AppDimensions.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mes produits', style: AppTextStyles.screenTitle),
                  productsAsync.when(
                    data: (products) => Text('${products.length} produits enregistrés', style: AppTextStyles.bodySecondary),
                    loading: () => const Text('Chargement...', style: AppTextStyles.bodySecondary),
                    error: (_, __) => const Text('Erreur produits', style: AppTextStyles.bodySecondary),
                  ),
                ],
              ),
            ),

            // Search Bar Unifiée
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimensions.l),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => ref.read(productsSearchProvider.notifier).state = val,
                style: AppTextStyles.bodyMain,
                decoration: InputDecoration(
                  hintText: 'Rechercher un produit...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.inputIcon),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.all(AppDimensions.m),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppDimensions.l),

            // Filtres (ListView horizontale harmonisée)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.l),
                children: [
                  _buildFilterChip('Tous'),
                  _buildFilterChip('Actifs'),
                  _buildFilterChip('Rupture'),
                  _buildFilterChip('Promotion'),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.m),

            // Products List
            Expanded(
              child: productsAsync.when(
                data: (_) => filteredProducts.isEmpty 
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.l),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        return ProductCard(
                          product: product,
                          onEdit: () {}, 
                          onDelete: () => ref.read(productsControllerProvider.notifier).deleteProduct(product.id),
                        );
                      },
                    ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Erreur: $e', style: AppTextStyles.bodySecondary)),
              ),
            ),

            // Action Principale
            Padding(
              padding: const EdgeInsets.all(AppDimensions.l),
              child: ScaleButton(
                text: 'Ajouter un produit',
                icon: Icons.add_rounded,
                onPressed: () => context.push(RouteNames.addProduct),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const ScaleBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildFilterChip(String label) {
    final activeFilter = ref.watch(productsFilterProvider);
    final isSelected = activeFilter == label;

    return Padding(
      padding: const EdgeInsets.only(right: AppDimensions.xs),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          ref.read(productsFilterProvider.notifier).state = label;
        },
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 13,
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMax),
          side: BorderSide(color: isSelected ? AppColors.primary : const Color(0xFFF1F5F9)),
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.inputIcon.withValues(alpha: 0.3)),
          const SizedBox(height: AppDimensions.m),
          const Text('Aucun produit trouvé', style: AppTextStyles.bodySecondary),
        ],
      ),
    );
  }
}
