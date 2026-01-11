import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/services/api_service.dart';
import 'data/models/personality_model.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/auth/register_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/chat/chat_page.dart';
import 'presentation/pages/mentors/mentors_list_page.dart';
import 'presentation/pages/mentors/mentor_detail_page.dart';
import 'presentation/pages/personality/personality_test_intro_page.dart';
import 'presentation/pages/personality/personality_test_page.dart';
import 'presentation/pages/personality/personality_result_page.dart';
import 'presentation/pages/documents/documents_page.dart';
import 'presentation/pages/profile/edit_profile_page.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/chat_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BrillioApp());
}

class BrillioApp extends StatelessWidget {
  const BrillioApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Instance partagée du service API
    final apiService = ApiService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => ChatProvider(apiService),
        ),
      ],
      child: MaterialApp(
        title: 'Brillio',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/home': (context) => const HomePage(),
          '/chat': (context) => const ChatPage(),
          '/mentors': (context) => const MentorsListPage(),
          '/documents': (context) => const DocumentsPage(),
          '/personality-intro': (context) => const PersonalityTestIntroPage(),
          '/personality-test': (context) => const PersonalityTestPage(),
          '/edit-profile': (context) => const EditProfilePage(),
        },
        onGenerateRoute: (settings) {
          // Route dynamique pour le détail mentor
          if (settings.name == '/mentor-detail') {
            final mentorId = settings.arguments as int;
            return MaterialPageRoute(
              builder: (context) => MentorDetailPage(mentorId: mentorId),
            );
          }
          // Route dynamique pour le résultat du test
          if (settings.name == '/personality-result') {
            final result = settings.arguments as PersonalityResult;
            return MaterialPageRoute(
              builder: (context) => PersonalityResultPage(result: result),
            );
          }
          return null;
        },
      ),
    );
  }
}

/// Écran de démarrage qui vérifie l'authentification
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.initialize();

    if (!mounted) return;

    // Attendre un peu pour montrer le splash screen
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    if (authProvider.isLoggedIn) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school,
                size: 60,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),

            // Nom de l'app
            const Text(
              'Brillio',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            // Slogan
            Text(
              'Ton avenir, ton choix',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            const SizedBox(height: 48),

            // Indicateur de chargement
            const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}
