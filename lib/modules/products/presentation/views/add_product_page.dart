import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/routes/route_names.dart';
import 'package:scale/shared/widgets/app_button.dart';
import 'package:scale/shared/widgets/app_text_field.dart';
import 'package:scale/shared/widgets/scale_app_bar.dart';
import 'package:scale/shared/widgets/scale_bottom_nav_bar.dart';
import 'package:scale/shared/widgets/help_bottom_sheet.dart';
import '../controllers/add_product_controller.dart';
import '../../domain/entities/attribute.dart';
import '../widgets/variants/variant_bottom_sheet.dart';
import '../widgets/variants/variant_attribute_card.dart';
import '../widgets/variants/variant_group_card.dart';
import '../widgets/variants/create_variant_bottom_sheet.dart';
import 'package:uuid/uuid.dart';

class AddProductPage extends ConsumerStatefulWidget {
  const AddProductPage({super.key});

  @override
  ConsumerState<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends ConsumerState<AddProductPage> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      ref.read(addProductControllerProvider.notifier).addImage(File(image.path));
    }
  }

  void _showHelp(String title, String description, IconData icon) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => HelpBottomSheet(title: title, description: description, icon: icon),
    );
  }

  void _showAttributeSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => const VariantBottomSheet(),
    );

    if (result != null) {
      ref.read(addProductControllerProvider.notifier).addAttribute(
        ProductAttribute(id: const Uuid().v4(), name: result['name'], values: result['values']),
      );
    }
  }

  void _showCreateGroupSheet() async {
    final state = ref.read(addProductControllerProvider);
    if (state.attributes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez ajouter une caractéristique (Couleur, Taille...) d''abord.')));
      return;
    }

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => CreateVariantBottomSheet(attributes: state.attributes),
    );

    if (result != null) {
      ref.read(addProductControllerProvider.notifier).createGroup(
        primaryValue: result['primary'],
        others: result['others'],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addProductControllerProvider);
    final notifier = ref.read(addProductControllerProvider.notifier);

    return Scaffold(
      appBar: const ScaleAppBar(showBackButton: true, title: 'Ajouter un produit'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. INFORMATIONS DU PRODUIT
            _buildSectionContainer(
              title: 'Informations du produit',
              helpTitle: 'Prix et Description',
              helpDesc: 'Définissez le prix du produit. Toutes les déclinaisons utiliseront ce prix, sauf si vous choisissez un prix différent pour l\'une d\'elles.',
              helpIcon: Icons.sell_outlined,
              children: [
                const Text('Photos du produit', style: AppTextStyles.label),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildAddPhotoCircle(_pickImage),
                    const SizedBox(width: 12),
                    ...List.generate(state.images.length, (index) => _buildPhotoThumbnail(state.images[index], () => notifier.removeImage(index))),
                    ...List.generate(3 - state.images.length, (_) => _buildEmptyPhotoSlot()),
                  ],
                ),
                const SizedBox(height: 24),
                _buildLabel('Nom du produit'),
                AppTextField(hintText: 'Ex: Nike Air Max', onChanged: notifier.updateName),
                const SizedBox(height: 16),
                _buildLabel('Catégorie'),
                DropdownButtonFormField<String>(
                  value: state.category,
                  hint: const Text('Choisir une catégorie'),
                  style: AppTextStyles.bodyMain,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: Color(0xFFF1F5F9), width: 1),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: Color(0xFFF1F5F9), width: 1),
                    ),
                  ),
                  items: ['Baskets', 'Vêtements', 'Électronique', 'Accessoires', 'Maison', 'Beauté'].map((cat) {
                    return DropdownMenuItem(value: cat, child: Text(cat));
                  }).toList(),
                  onChanged: notifier.updateCategory,
                ),
                const SizedBox(height: 16),
                _buildLabel('Description'),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: TextEditingController(text: state.description),
                        hintText: 'Décrivez votre produit...',
                        maxLines: 4,
                        onChanged: notifier.updateDescription,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildActionCircle(
                      icon: Icons.auto_awesome_outlined, 
                      onTap: notifier.generateDescription,
                      tooltip: 'Écrire pour moi',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Prix de vente'),
                          AppTextField(hintText: '0 DA', keyboardType: TextInputType.number, onChanged: (v) => notifier.updatePrice(double.tryParse(v) ?? 0)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Prix en solde'),
                          AppTextField(hintText: 'Facultatif', keyboardType: TextInputType.number, onChanged: (v) => notifier.updatePromoPrice(double.tryParse(v))),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 2. SECTION MODÈLES ET TAILLES
            _buildSectionContainer(
              title: 'Modèles et Tailles',
              helpTitle: 'Modèles (Variantes)',
              helpDesc: 'Un groupe permet de regrouper plusieurs variantes qui partagent les mêmes photos et le même prix (ex: Toutes les tailles du modèle Vert).',
              helpIcon: Icons.style_outlined,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Vendre ce produit en plusieurs modèles', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                    Switch.adaptive(
                      value: state.hasVariants,
                      activeTrackColor: Colors.black,
                      onChanged: notifier.toggleHasVariants,
                    ),
                  ],
                ),
                if (state.hasVariants) ...[
                  const SizedBox(height: 24),
                  const Text('CARACTÉRISTIQUES DISPONIBLES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 0.5)),
                  const SizedBox(height: 16),
                  ...state.attributes.map((attr) => VariantAttributeCard(
                    attribute: attr,
                    onEdit: () {}, 
                    onDelete: () => notifier.removeAttribute(attr.id),
                  )),
                  _buildDashedButton('Ajouter une caractéristique (Couleur, Taille...)', _showAttributeSheet),
                  
                  if (state.attributes.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    const Text('GROUPES CRÉÉS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 0.5)),
                    const SizedBox(height: 16),
                    
                    ...state.variantGroups.map((group) => VariantGroupCard(
                      group: group,
                      productPrice: state.price,
                      onUpdate: notifier.updateGroup,
                      onDelete: () => notifier.removeGroup(group.id),
                      onUpdateStock: (s) => notifier.updateGroupStock(group.id, s),
                    )),

                    const SizedBox(height: 8),
                    AppButton(
                      text: '+ Créer un groupe de modèles',
                      onPressed: _showCreateGroupSheet,
                    ),
                  ]
                ]
              ],
            ),

            const SizedBox(height: 24),

            // 3. SECTION LIVRAISON
            _buildSectionContainer(
              title: 'Livraison',
              helpTitle: 'Livraison',
              helpDesc: 'Activez ou désactivez la livraison pour ce produit spécifique.',
              helpIcon: Icons.local_shipping_outlined,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Proposer la livraison', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          SizedBox(height: 4),
                          Text('Utilisera vos tarifs de livraison habituels.', style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: state.isDeliveryEnabled,
                      activeTrackColor: Colors.black,
                      onChanged: notifier.toggleDelivery,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),
            _buildIASection(),
            const SizedBox(height: 32),

            AppButton(
              text: 'Publier le produit',
              isLoading: state.isLoading,
              onPressed: () {},
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: const ScaleBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildSectionContainer({
    required String title, 
    required List<Widget> children,
    String? helpTitle,
    String? helpDesc,
    IconData? helpIcon,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              if (helpTitle != null)
                IconButton(
                  onPressed: () => _showHelp(helpTitle, helpDesc!, helpIcon!),
                  icon: const Icon(Icons.help_outline_rounded, size: 20, color: AppColors.textSecondary),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    );
  }

  Widget _buildAddPhotoCircle(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
        child: const Icon(Icons.add_a_photo_outlined, color: AppColors.textSecondary, size: 20),
      ),
    );
  }

  Widget _buildPhotoThumbnail(File file, VoidCallback onDelete) {
    return Container(
      margin: const EdgeInsets.only(left: 12),
      width: 60,
      height: 60,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), image: DecorationImage(image: FileImage(file), fit: BoxFit.cover)),
      child: Align(
        alignment: Alignment.topRight,
        child: GestureDetector(
          onTap: onDelete,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            child: const Icon(Icons.close, color: Colors.white, size: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyPhotoSlot() {
    return Container(
      margin: const EdgeInsets.only(left: 12),
      width: 60, height: 60,
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildDashedButton(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8F0), style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_circle_outline, size: 20),
            const SizedBox(width: 8),
            Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCircle({required IconData icon, required VoidCallback onTap, String? tooltip}) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: tooltip ?? '',
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)],
          ),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildIASection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => context.push(RouteNames.aiConfig),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Configurer le Commercial IA', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
