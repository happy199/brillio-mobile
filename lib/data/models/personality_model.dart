/// Modèle représentant une question du test de personnalité
class PersonalityQuestion {
  final int id;
  final String text;
  final List<QuestionOption> options;

  PersonalityQuestion({
    required this.id,
    required this.text,
    required this.options,
  });

  factory PersonalityQuestion.fromJson(Map<String, dynamic> json) {
    return PersonalityQuestion(
      id: json['id'] as int,
      text: json['text'] as String,
      options: (json['options'] as List<dynamic>)
          .map((e) => QuestionOption.fromJson(e))
          .toList(),
    );
  }
}

/// Option de réponse à une question
class QuestionOption {
  final int value;
  final String label;

  QuestionOption({
    required this.value,
    required this.label,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      value: json['value'] as int,
      label: json['label'] as String,
    );
  }
}

/// Résultat complet du test de personnalité
class PersonalityResult {
  final String personalityType;
  final String personalityLabel;
  final String personalityDescription;
  final Map<String, int> traitsScores;
  final String completedAt;

  PersonalityResult({
    required this.personalityType,
    required this.personalityLabel,
    required this.personalityDescription,
    required this.traitsScores,
    required this.completedAt,
  });

  factory PersonalityResult.fromJson(Map<String, dynamic> json) {
    final scores = json['traits_scores'] as Map<String, dynamic>;
    return PersonalityResult(
      personalityType: json['personality_type'] as String,
      personalityLabel: json['personality_label'] as String,
      personalityDescription: json['personality_description'] as String,
      traitsScores: scores.map((k, v) => MapEntry(k, v as int)),
      completedAt: json['completed_at'] as String,
    );
  }

  /// Retourne les traits principaux formatés
  List<PersonalityTrait> get mainTraits {
    return [
      PersonalityTrait(
        name: personalityType[0] == 'E' ? 'Extraversion' : 'Introversion',
        opposingName: personalityType[0] == 'E' ? 'Introversion' : 'Extraversion',
        score: personalityType[0] == 'E'
            ? traitsScores['extraversion'] ?? 50
            : traitsScores['introversion'] ?? 50,
        letter: personalityType[0],
      ),
      PersonalityTrait(
        name: personalityType[1] == 'S' ? 'Sensation' : 'Intuition',
        opposingName: personalityType[1] == 'S' ? 'Intuition' : 'Sensation',
        score: personalityType[1] == 'S'
            ? traitsScores['sensing'] ?? 50
            : traitsScores['intuition'] ?? 50,
        letter: personalityType[1],
      ),
      PersonalityTrait(
        name: personalityType[2] == 'T' ? 'Pensée' : 'Sentiment',
        opposingName: personalityType[2] == 'T' ? 'Sentiment' : 'Pensée',
        score: personalityType[2] == 'T'
            ? traitsScores['thinking'] ?? 50
            : traitsScores['feeling'] ?? 50,
        letter: personalityType[2],
      ),
      PersonalityTrait(
        name: personalityType[3] == 'J' ? 'Jugement' : 'Perception',
        opposingName: personalityType[3] == 'J' ? 'Perception' : 'Jugement',
        score: personalityType[3] == 'J'
            ? traitsScores['judging'] ?? 50
            : traitsScores['perceiving'] ?? 50,
        letter: personalityType[3],
      ),
    ];
  }
}

/// Trait de personnalité individuel
class PersonalityTrait {
  final String name;
  final String opposingName;
  final int score;
  final String letter;

  PersonalityTrait({
    required this.name,
    required this.opposingName,
    required this.score,
    required this.letter,
  });
}

/// Statut du test de personnalité
class PersonalityStatus {
  final bool hasCompleted;
  final String? personalityType;
  final String? personalityLabel;
  final String? completedAt;

  PersonalityStatus({
    required this.hasCompleted,
    this.personalityType,
    this.personalityLabel,
    this.completedAt,
  });

  factory PersonalityStatus.fromJson(Map<String, dynamic> json) {
    return PersonalityStatus(
      hasCompleted: json['has_completed'] as bool,
      personalityType: json['personality_type'] as String?,
      personalityLabel: json['personality_label'] as String?,
      completedAt: json['completed_at'] as String?,
    );
  }
}
