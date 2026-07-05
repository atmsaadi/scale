import 'package:equatable/equatable.dart';

enum AiPersonality { professionnel, amical, dynamique, persuasif }
enum AiTone { formel, equilibre, chaleureux }
enum AiGoal { informer, convaincre, conclure, maximiser }

class AiConfig extends Equatable {
  final bool isActive;
  final AiPersonality personality;
  final List<String> languages;
  final AiTone tone;
  final AiGoal goal;
  final List<String> requiredInfos;
  final String productKnowledge;
  final String additionalInstructions;

  const AiConfig({
    this.isActive = true,
    this.personality = AiPersonality.professionnel,
    this.languages = const ['Français'],
    this.tone = AiTone.equilibre,
    this.goal = AiGoal.convaincre,
    this.requiredInfos = const ['Nom', 'Téléphone'],
    this.productKnowledge = '',
    this.additionalInstructions = '',
  });

  @override
  List<Object?> get props => [
    isActive, personality, languages, tone, goal, 
    requiredInfos, productKnowledge, additionalInstructions
  ];

  AiConfig copyWith({
    bool? isActive,
    AiPersonality? personality,
    List<String>? languages,
    AiTone? tone,
    AiGoal? goal,
    List<String>? requiredInfos,
    String? productKnowledge,
    String? additionalInstructions,
  }) {
    return AiConfig(
      isActive: isActive ?? this.isActive,
      personality: personality ?? this.personality,
      languages: languages ?? this.languages,
      tone: tone ?? this.tone,
      goal: goal ?? this.goal,
      requiredInfos: requiredInfos ?? this.requiredInfos,
      productKnowledge: productKnowledge ?? this.productKnowledge,
      additionalInstructions: additionalInstructions ?? this.additionalInstructions,
    );
  }
}
