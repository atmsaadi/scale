import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/ai_config.dart';

class AiConfigController extends StateNotifier<AiConfig> {
  AiConfigController() : super(const AiConfig());

  void toggleStatus() => state = state.copyWith(isActive: !state.isActive);
  
  void updatePersonality(AiPersonality p) => state = state.copyWith(personality: p);
  
  void toggleLanguage(String lang) {
    final langs = List<String>.from(state.languages);
    if (langs.contains(lang)) {
      langs.remove(lang);
    } else {
      langs.add(lang);
    }
    state = state.copyWith(languages: langs);
  }

  void updateTone(AiTone t) => state = state.copyWith(tone: t);
  
  void updateGoal(AiGoal g) => state = state.copyWith(goal: g);
  
  void toggleInfo(String info) {
    final infos = List<String>.from(state.requiredInfos);
    if (infos.contains(info)) {
      infos.remove(info);
    } else {
      infos.add(info);
    }
    state = state.copyWith(requiredInfos: infos);
  }

  void updateKnowledge(String text) => state = state.copyWith(productKnowledge: text);
  void updateInstructions(String text) => state = state.copyWith(additionalInstructions: text);
}

final aiConfigControllerProvider = StateNotifierProvider.autoDispose<AiConfigController, AiConfig>((ref) {
  return AiConfigController();
});
