import 'package:flutter/material.dart';
import '../../core/theme/gradient_button.dart';
import '../../core/theme/app_theme.dart';

class OnboardingNavigation extends StatelessWidget {
  final int currentIndex;
  final int totalPages;

  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onFinish;

  const OnboardingNavigation({
    super.key,
    required this.currentIndex,
    required this.totalPages,
    required this.onNext,
    required this.onPrevious,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final isFirstPage = currentIndex == 0;
    final isLastPage = currentIndex == totalPages - 1;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: isFirstPage
          // Première page
          ? Center(
              child: SizedBox(
                width: 300,
                child: GradientButton(
                  text: "Suivant",
                  onPressed: onNext,
                ),
              ),
            )

          // Pages suivantes
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: onPrevious,
                  child: const Text(
                    'Précédent',
                    style: TextStyle(
                      fontFamily: 'TTFirsNeue-DemiBold',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: GradientButton(
                    text: isLastPage ? "Commencer" : "Suivant",
                    onPressed: isLastPage ? onFinish : onNext,
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'TTFirsNeue-DemiBold',
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
