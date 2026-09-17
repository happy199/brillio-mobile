import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:brillio_mobile/widgets/onboarding/content.dart';
import 'package:brillio_mobile/widgets/onboarding/indicator.dart';
import 'package:brillio_mobile/widgets/onboarding/navigation.dart';
import 'package:brillio_mobile/data/models/onboarding_item.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
  
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();

  int _currentPage = 0;
  bool _imagesPrecached = false;

  final List<OnboardingItem> onboardingData = [

    OnboardingItem(
      image: 'assets/images/onboarding_image_1.jpg',
      title: 'Bienvenue sur Brillio',
      description:
          'La plateforme d\'orientation professionnelle pour les jeunes africains.',
      imageWidth: 358,
      imageHeight: 358,

      backgroundColor: const Color(0xFFF6F7FC),
    ),


    OnboardingItem(
      image: 'assets/images/onboarding_image_2.jpg',
      title: 'Inspire toi de modèles',
      description:
          'Explore les parcours de professionnels africains qui ont réussi dans ton domaine d\'intérêt et apprends de leur expérience.',

      imageWidth: 358,
      imageHeight: 563,

      backgroundColor: const Color(0xFFF6F7FC),
    ),


   OnboardingItem(
      image: 'assets/images/onboarding_image_3.jpg',
      title: 'Commence maintenant',
      description:
          'Crée ton compte et découvre les métiers faits pour toi.',
      imageWidth: 376,
      imageHeight: 563,

      backgroundColor: const Color(0xFFF6F7FC),
    ),

  ];


  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_imagesPrecached) {
      for (final item in onboardingData) {
        precacheImage(
          AssetImage(item.image),
          context,
        );
      }

      _imagesPrecached = true;
    }
  }


  void _nextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }


  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }


  Future<void> _skipOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('onboarding_done', true);

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      '/register-profile-selection',
    );
  }


  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      'onboarding_done',
      true,
    );

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      '/register-profile-selection',
    );
  }


  @override
  Widget build(BuildContext context) {
    final currentBackground =
        onboardingData[_currentPage].backgroundColor;

    return Scaffold(
      backgroundColor: currentBackground,

      body: SafeArea(
        child: Column(
          children: [

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingData.length,

                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },

                itemBuilder: (context, index) {

                  final item = onboardingData[index];

                  return OnboardingContent(

                    logo:
                        'assets/images/LOGO BRILLIO NOIR 1.png',

                    image: item.image,

                    title: item.title,

                    description: item.description,

                    backgroundColor:
                        item.backgroundColor,

                    imageWidth: 
                      item.imageWidth,

                    imageHeight: 
                      item.imageHeight,

                    onSkip:
                        _skipOnboarding,
                  );
                },
              ),
            ),


            OnboardingIndicator(
              currentIndex: _currentPage,
              count: onboardingData.length,
            ),


            const SizedBox(height: 20),


            OnboardingNavigation(
              currentIndex: _currentPage,
              totalPages: onboardingData.length,
              onNext: _nextPage,
              onPrevious: _previousPage,
              onFinish: _finishOnboarding,
            ),


            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}