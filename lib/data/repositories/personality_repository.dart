import '../models/personality_model.dart';
import '../services/api_service.dart';
import '../../core/constants/api_constants.dart';

/// Repository pour le test de personnalité
class PersonalityRepository {
  final ApiService _apiService;

  PersonalityRepository(this._apiService);

  /// Récupère les questions du test
  Future<PersonalityQuestionsResult> getQuestions({String locale = 'fr'}) async {
    final response = await _apiService.get(
      ApiConstants.personalityQuestions,
      queryParams: {'locale': locale},
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final questions = (data['questions'] as List<dynamic>)
          .map((e) => PersonalityQuestion.fromJson(e))
          .toList();

      return PersonalityQuestionsResult.success(
        questions: questions,
        totalQuestions: data['total_questions'] as int,
      );
    }

    return PersonalityQuestionsResult.error(
      message: response.message ?? 'Erreur lors du chargement des questions',
    );
  }

  /// Soumet les réponses au test
  Future<PersonalitySubmitResult> submitTest(Map<int, int> responses) async {
    final response = await _apiService.post(
      ApiConstants.personalitySubmit,
      body: {
        'responses': responses.map((k, v) => MapEntry(k.toString(), v)),
      },
    );

    if (response.success && response.data != null) {
      final result = PersonalityResult.fromJson(response.data);
      return PersonalitySubmitResult.success(result: result);
    }

    return PersonalitySubmitResult.error(
      message: response.message ?? 'Erreur lors de la soumission du test',
    );
  }

  /// Récupère le statut du test pour l'utilisateur connecté
  Future<PersonalityStatusResult> getStatus() async {
    final response = await _apiService.get(ApiConstants.personalityStatus);

    if (response.success && response.data != null) {
      final status = PersonalityStatus.fromJson(response.data);
      return PersonalityStatusResult.success(status: status);
    }

    return PersonalityStatusResult.error(
      message: response.message ?? 'Erreur lors de la vérification du statut',
    );
  }

  /// Récupère le résultat complet du test
  Future<PersonalitySubmitResult> getResult({int? userId}) async {
    final endpoint = userId != null
        ? '${ApiConstants.personalityResult}/$userId'
        : ApiConstants.personalityResult;

    final response = await _apiService.get(endpoint);

    if (response.success && response.data != null) {
      final result = PersonalityResult.fromJson(response.data);
      return PersonalitySubmitResult.success(result: result);
    }

    return PersonalitySubmitResult.error(
      message: response.message ?? 'Résultat non trouvé',
    );
  }
}

/// Résultat de la récupération des questions
class PersonalityQuestionsResult {
  final bool success;
  final List<PersonalityQuestion>? questions;
  final int? totalQuestions;
  final String? message;

  PersonalityQuestionsResult({
    required this.success,
    this.questions,
    this.totalQuestions,
    this.message,
  });

  factory PersonalityQuestionsResult.success({
    required List<PersonalityQuestion> questions,
    required int totalQuestions,
  }) {
    return PersonalityQuestionsResult(
      success: true,
      questions: questions,
      totalQuestions: totalQuestions,
    );
  }

  factory PersonalityQuestionsResult.error({required String message}) {
    return PersonalityQuestionsResult(success: false, message: message);
  }
}

/// Résultat de la soumission du test
class PersonalitySubmitResult {
  final bool success;
  final PersonalityResult? result;
  final String? message;

  PersonalitySubmitResult({
    required this.success,
    this.result,
    this.message,
  });

  factory PersonalitySubmitResult.success({required PersonalityResult result}) {
    return PersonalitySubmitResult(success: true, result: result);
  }

  factory PersonalitySubmitResult.error({required String message}) {
    return PersonalitySubmitResult(success: false, message: message);
  }
}

/// Résultat de la vérification du statut
class PersonalityStatusResult {
  final bool success;
  final PersonalityStatus? status;
  final String? message;

  PersonalityStatusResult({
    required this.success,
    this.status,
    this.message,
  });

  factory PersonalityStatusResult.success({required PersonalityStatus status}) {
    return PersonalityStatusResult(success: true, status: status);
  }

  factory PersonalityStatusResult.error({required String message}) {
    return PersonalityStatusResult(success: false, message: message);
  }
}
