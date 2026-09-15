import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Page d'introduction au test de personnalité
class PersonalityTestIntroPage extends StatelessWidget {
  const PersonalityTestIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Illustration
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor1.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.psychology,
                  size: 80,
                  color: AppTheme.primaryColor1,
                ),
              ),
              const SizedBox(height: 40),

              // Titre
              const Text(
                'Découvre ta personnalité',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Description
              Text(
                'Ce test basé sur les 16 types de personnalité t\'aidera à mieux te connaître et à trouver des métiers qui te correspondent.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Infos sur le test
              _InfoCard(
                icon: Icons.timer_outlined,
                title: '10-15 minutes',
                subtitle: 'Durée estimée du test',
              ),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.quiz_outlined,
                title: '20 questions',
                subtitle: 'Réponds honnêtement',
              ),
              const SizedBox(height: 12),
              _InfoCard(
                icon: Icons.lightbulb_outlined,
                title: 'Résultats personnalisés',
                subtitle: 'Découvre ton profil unique',
              ),

              const Spacer(),

              // Bouton commencer
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/personality-test');
                  },
                  child: const Text('Commencer le test'),
                ),
              ),
              const SizedBox(height: 12),

              // Bouton retour
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Plus tard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor1.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryColor1,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
