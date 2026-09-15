import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class OnboardingContent extends StatelessWidget {
  final String logo;
  final String image;
  final String title;
  final String description;
  final VoidCallback onSkip;
  final Color backgroundColor;

  // Position responsive de l'image dans le Mask Group
 
  final double imageWidth;
  final double imageHeight;

  final double borderRadius;

  const OnboardingContent({
  super.key,
  required this.logo,
  required this.image,
  required this.title,
  required this.description,
  required this.onSkip,
  required this.backgroundColor,

  required this.imageWidth,
  required this.imageHeight,

  
  this.borderRadius = 25,
});


  @override
  Widget build(BuildContext context) {

    final screenWidth = MediaQuery.of(context).size.width;
    final imageContainerSize = screenWidth * 0.9;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Logo + bouton Passer
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset(
                logo,
                width: 78,
                height: 30,
                fit: BoxFit.contain,
              ),
              SizedBox(
                width: 69,
                height: 30,
                child: TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                  ),

                  child: const Text(
                    "Passer",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: "TTFirsNeue-DemiBold",
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),

          Expanded(
            child: Center(
              child: Container(
                width: imageContainerSize,
                height: imageContainerSize,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(borderRadius),
                ),

                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(borderRadius),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        child: Image.asset(
                          image,
                          width: imageWidth * imageContainerSize / 358,
                          height: imageHeight * imageContainerSize / 358,
                          fit: BoxFit.fill,
                        ),
                        ),
                      
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 40),

          // TITRE
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily:
                  "HeadingNowTrial-05Medium",
              color:
                  AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          // DESCRIPTION
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontFamily:
                  "TTFirsNeue-Regular",
              color:
                  AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}