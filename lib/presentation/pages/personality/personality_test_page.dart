import 'package:flutter/material.dart';
//import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/personality_model.dart';
import '../../../data/repositories/personality_repository.dart';
import '../../../data/services/api_service.dart';

/// Page du test de personnalité
class PersonalityTestPage extends StatefulWidget {
  const PersonalityTestPage({super.key});

  @override
  State<PersonalityTestPage> createState() => _PersonalityTestPageState();
}

class _PersonalityTestPageState extends State<PersonalityTestPage> {
  late final PersonalityRepository _repository;

  List<PersonalityQuestion> _questions = [];
  Map<int, int> _answers = {};
  int _currentQuestionIndex = 0;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repository = PersonalityRepository(ApiService());
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _repository.getQuestions();

    setState(() {
      _isLoading = false;
      if (result.success && result.questions != null) {
        _questions = result.questions!;
      } else {
        _error = result.message ?? 'Erreur lors du chargement';
      }
    });
  }

  void _selectAnswer(int value) {
    setState(() {
      _answers[_questions[_currentQuestionIndex].id] = value;
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (_currentQuestionIndex > 0) {
      setState(() {
        _currentQuestionIndex--;
      });
    }
  }

  Future<void> _submitTest() async {
    if (_answers.length < _questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez répondre à toutes les questions'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final result = await _repository.submitTest(_answers);

    setState(() => _isSubmitting = false);

    if (result.success && result.result != null && mounted) {
      Navigator.of(context).pushReplacementNamed(
        '/personality-result',
        arguments: result.result,
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Erreur lors de l\'envoi'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test de personnalité'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitConfirmation(),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadQuestions,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_questions.isEmpty) {
      return const Center(child: Text('Aucune question disponible'));
    }

    final question = _questions[_currentQuestionIndex];
    final currentAnswer = _answers[question.id];

    return Column(
      children: [
        // Barre de progression
        LinearProgressIndicator(
          value: (_currentQuestionIndex + 1) / _questions.length,
          backgroundColor: Colors.grey.shade200,
          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor1),
        ),

        // Compteur de questions
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Question ${_currentQuestionIndex + 1} sur ${_questions.length}',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        // Question
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  question.text,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),

                // Options de réponse (échelle de Likert)
                _buildAnswerOption(
                  value: 1,
                  label: 'Pas du tout d\'accord',
                  isSelected: currentAnswer == 1,
                ),
                _buildAnswerOption(
                  value: 2,
                  label: 'Plutôt pas d\'accord',
                  isSelected: currentAnswer == 2,
                ),
                _buildAnswerOption(
                  value: 3,
                  label: 'Neutre',
                  isSelected: currentAnswer == 3,
                ),
                _buildAnswerOption(
                  value: 4,
                  label: 'Plutôt d\'accord',
                  isSelected: currentAnswer == 4,
                ),
                _buildAnswerOption(
                  value: 5,
                  label: 'Tout à fait d\'accord',
                  isSelected: currentAnswer == 5,
                ),
              ],
            ),
          ),
        ),

        // Navigation
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                if (_currentQuestionIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousQuestion,
                      child: const Text('Précédent'),
                    ),
                  ),
                if (_currentQuestionIndex > 0) const SizedBox(width: 12),
                Expanded(
                  child: _currentQuestionIndex == _questions.length - 1
                      ? ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitTest,
                          child: _isSubmitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Terminer'),
                        )
                      : ElevatedButton(
                          onPressed: currentAnswer != null ? _nextQuestion : null,
                          child: const Text('Suivant'),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerOption({
    required int value,
    required String label,
    required bool isSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _selectAnswer(value),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryColor1.withOpacity(0.1)
                : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppTheme.primaryColor1 : Colors.grey.shade200,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryColor1
                        : Colors.grey.shade400,
                    width: 2,
                  ),
                  color: isSelected ? AppTheme.primaryColor1 : Colors.transparent,
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? AppTheme.primaryColor1 : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quitter le test ?'),
        content: const Text(
          'Tes réponses ne seront pas sauvegardées. Es-tu sûr de vouloir quitter ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continuer'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text(
              'Quitter',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}
