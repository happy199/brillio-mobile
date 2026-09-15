import 'package:flutter/material.dart';


class OnboardingItem {
  final String image;
  final String title;
  final String description;

  // Position dans le Mask Group
  final double imageTopFactor;
  final double imageLeftFactor;

  // Dimensions de l'image dans Figma
  final double imageWidth;
  final double imageHeight;

  final Color backgroundColor;

  const OnboardingItem({
    required this.image,
    required this.title,
    required this.description,
    this.imageTopFactor = 0,
    this.imageLeftFactor = 0,
    required this.imageWidth,
    required this.imageHeight,
    required this.backgroundColor,
  });
}
