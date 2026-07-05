import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/scale_app_bar.dart';
import '../../../../shared/widgets/scale_bottom_nav_bar.dart';
import '../controllers/ai_config_controller.dart';
import '../../domain/entities/ai_config.dart';

class AiConfigPage extends ConsumerWidget {
  const AiConfigPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(aiConfigControllerProvider);
    final notifier = ref.read(aiConfigControllerProvider.notifier);

    return Scaffold(
      appBar: const ScaleAppBar(showBackButton: true, title: 'IA WhatsApp'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Commercial IA', style: AppTextStyles.screenTitle),
            const SizedBox(height: 8),
            const Text(
              'Personnalisez la façon dont votre Commercial IA accueille, conseille et conclut les ventes avec vos clients sur WhatsApp.',
              style: AppTextStyles.screenSubtitle,
            ),
            const SizedBox(height: 32),

            // 1. CARD STATUS
            _buildSectionContainer(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(color: Color(0xFFF1F5F9), shape: BoxShape.circle),
                    child: const Icon(Icons.analytics_outlined, color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Row(
                          children: [
                            Container(width: 6, height: 6, decoration: BoxDecoration(color: state.isActive ? AppColors.success : AppColors.error, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text(state.isActive ? 'Actif' : 'Inactif', 
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: state.isActive ? AppColors.success : AppColors.error)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: notifier.toggleStatus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: Text(state.isActive ? 'Désactiver' : 'Activer'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 2. PERSONNALITÉ
            _buildSectionContainer(
              title: 'Personnalité',
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 3,
                children: AiPersonality.values.map((p) => _buildSelectionTag(
                  label: _getPersonalityLabel(p),
                  isSelected: state.personality == p,
                  onTap: () => notifier.updatePersonality(p),
                )).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // 3. LANGUE
            _buildSectionContainer(
              title: 'Langue',
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: ['Français', 'Arabe', 'Darija', 'Anglais'].map((l) => _buildFilterChip(
                  label: l,
                  isSelected: state.languages.contains(l),
                  onTap: () => notifier.toggleLanguage(l),
                )).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // 4. TON DE COMMUNICATION
            _buildSectionContainer(
              title: 'Ton de communication',
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(25)),
                child: Row(
                  children: AiTone.values.map((t) => Expanded(
                    child: GestureDetector(
                      onTap: () => notifier.updateTone(t),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: state.tone == t ? Colors.black : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getToneLabel(t),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: state.tone == t ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  )).toList(),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 5. OBJECTIF PRINCIPAL
            _buildSectionContainer(
              title: 'Objectif principal',
              child: Column(
                children: AiGoal.values.map((g) => _buildRadioOption(
                  label: _getGoalLabel(g),
                  isSelected: state.goal == g,
                  onTap: () => notifier.updateGoal(g),
                )).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // 6. INFORMATIONS À RÉCUPÉRER
            _buildSectionContainer(
              title: 'Informations à récupérer',
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: ['Nom', 'Téléphone', 'Wilaya', 'Commune', 'Adresse complète'].map((info) => 
                  _buildCheckboxOption(
                    label: info,
                    isSelected: state.requiredInfos.contains(info),
                    onTap: () => notifier.toggleInfo(info),
                  )
                ).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // 7. CONNAISSANCE DU PRODUIT
            _buildSectionContainer(
              title: 'Connaissance du produit',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('INFORMATIONS IMPORTANTES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8))),
                  const SizedBox(height: 12),
                  AppTextField(
                    hintText: 'Décrivez les points forts du produit, les garanties, les détails de livraison...',
                    maxLines: 5,
                    onChanged: notifier.updateKnowledge,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 8. INSTRUCTIONS SUPPLÉMENTAIRES
            _buildSectionContainer(
              title: 'Instructions supplémentaires',
              child: AppTextField(
                hintText: 'Exemples : Ne jamais accorder plus de 10% de remise. Toujours proposer un deuxième produit...',
                maxLines: 4,
                onChanged: notifier.updateInstructions,
              ),
            ),

            const SizedBox(height: 32),

            AppButton(
              text: 'Enregistrer la configuration',
              onPressed: () => context.pop(),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Annuler', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: const ScaleBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildSectionContainer({String? title, required Widget child, EdgeInsets? padding}) {
    return Container(
      padding: padding ?? const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 20),
          ],
          child,
        ],
      ),
    );
  }

  Widget _buildSelectionTag({required String label, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? Colors.black : const Color(0xFFE2E8F0), width: isSelected ? 2 : 1),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
      ),
    );
  }

  Widget _buildFilterChip({required String label, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }

  Widget _buildRadioOption({required String label, required bool isSelected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? Colors.black : const Color(0xFFE2E8F0), width: isSelected ? 6 : 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxOption({required String label, required bool isSelected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 150,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(isSelected ? Icons.check_circle : Icons.radio_button_unchecked, 
              size: 20, color: isSelected ? Colors.black : const Color(0xFFE2E8F0)),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  String _getPersonalityLabel(AiPersonality p) {
    switch (p) {
      case AiPersonality.professionnel: return 'Professionnel';
      case AiPersonality.amical: return 'Amical';
      case AiPersonality.dynamique: return 'Dynamique';
      case AiPersonality.persuasif: return 'Persuasif';
    }
  }

  String _getToneLabel(AiTone t) {
    switch (t) {
      case AiTone.formel: return 'FORMEL';
      case AiTone.equilibre: return 'ÉQUILIBRÉ';
      case AiTone.chaleureux: return 'CHALEUREUX';
    }
  }

  String _getGoalLabel(AiGoal g) {
    switch (g) {
      case AiGoal.informer: return 'Informer';
      case AiGoal.convaincre: return 'Convaincre';
      case AiGoal.conclure: return 'Conclure rapidement';
      case AiGoal.maximiser: return 'Maximiser les ventes';
    }
  }
}
