import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/personality_model.dart';

/// Page de résultat du test de personnalité
class PersonalityResultPage extends StatelessWidget {
  final PersonalityResult result;

  const PersonalityResultPage({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Badge du type
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor1,
                      AppTheme.primaryColor1.withOpacity(0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor1.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    result.personalityType,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Label du type
              Text(
                result.personalityLabel,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Description
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  result.personalityDescription,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),

              // Scores des traits
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Tes traits de personnalité',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (result.traitsScores != null) ...[
                _TraitBar(
                  leftLabel: 'Introverti (I)',
                  rightLabel: 'Extraverti (E)',
                  value: (result.traitsScores['E'] ?? 50) / 100,
                ),
                _TraitBar(
                  leftLabel: 'Sensation (S)',
                  rightLabel: 'Intuition (N)',
                  value: (result.traitsScores['N'] ?? 50) / 100,
                ),
                _TraitBar(
                  leftLabel: 'Pensée (T)',
                  rightLabel: 'Sentiment (F)',
                  value: (result.traitsScores['F'] ?? 50) / 100,
                ),
                _TraitBar(
                  leftLabel: 'Jugement (J)',
                  rightLabel: 'Perception (P)',
                  value: (result.traitsScores['P'] ?? 50) / 100,
                ),
              ],

              const SizedBox(height: 32),

              // Carrières suggérées
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor1.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: AppTheme.primaryColor1,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Métiers qui te correspondent',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _getCareerSuggestions(result.personalityType),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Boutons d'action
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/home',
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home),
                  label: const Text('Retour à l\'accueil'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/mentors');
                  },
                  icon: const Icon(Icons.people),
                  label: const Text('Découvrir les mentors'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed('/chat');
                },
                icon: const Icon(Icons.chat),
                label: const Text('Parler avec Brillio'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getCareerSuggestions(String type) {
    final suggestions = {
      'INTJ': 'Ingénieur logiciel, Data Scientist, Architecte, Chercheur, Consultant stratégique',
      'INTP': 'Développeur, Analyste, Physicien, Économiste, Philosophe',
      'ENTJ': 'Chef d\'entreprise, Directeur, Avocat, Consultant, Ingénieur',
      'ENTP': 'Entrepreneur, Ingénieur, Avocat, Journaliste, Marketeur',
      'INFJ': 'Psychologue, Écrivain, Conseiller, Professeur, Designer',
      'INFP': 'Écrivain, Artiste, Psychologue, Designer, Travailleur social',
      'ENFJ': 'Enseignant, Coach, RH, Marketeur, Travailleur social',
      'ENFP': 'Journaliste, Coach, Publicitaire, Conseiller, Artiste',
      'ISTJ': 'Comptable, Administrateur, Militaire, Analyste, Ingénieur',
      'ISFJ': 'Infirmier, Enseignant, Administrateur, Bibliothécaire, RH',
      'ESTJ': 'Manager, Militaire, Juge, Analyste financier, Directeur',
      'ESFJ': 'Infirmier, Enseignant, RH, Commercial, Assistant social',
      'ISTP': 'Mécanicien, Ingénieur, Pilote, Analyste, Technicien',
      'ISFP': 'Artiste, Designer, Chef cuisinier, Vétérinaire, Infirmier',
      'ESTP': 'Commercial, Entrepreneur, Pompier, Marketeur, Sportif',
      'ESFP': 'Artiste, Commercial, Animateur, Designer, Coach sportif',
    };
    return suggestions[type] ?? 'Explore différents domaines selon tes intérêts';
  }
}

class _TraitBar extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final double value;

  const _TraitBar({
    required this.leftLabel,
    required this.rightLabel,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                leftLabel,
                style: TextStyle(
                  fontSize: 12,
                  color: value < 0.5 ? AppTheme.primaryColor1 : Colors.grey.shade600,
                  fontWeight: value < 0.5 ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              Text(
                rightLabel,
                style: TextStyle(
                  fontSize: 12,
                  color: value >= 0.5 ? AppTheme.primaryColor1 : Colors.grey.shade600,
                  fontWeight: value >= 0.5 ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor1,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Positioned(
                left: (MediaQuery.of(context).size.width - 48) * value - 6,
                child: Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: -2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryColor1,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${(value * 100).round()}%',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
