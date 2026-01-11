import '../models/mentor_model.dart';
import '../services/api_service.dart';
import '../../core/constants/api_constants.dart';

/// Repository pour les mentors
class MentorRepository {
  final ApiService _apiService;

  MentorRepository(this._apiService);

  /// Récupère la liste des mentors publiés
  Future<MentorsListResult> getMentors({
    String? specialization,
    String? country,
    String? search,
    int page = 1,
    int perPage = 15,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'per_page': perPage.toString(),
    };

    if (specialization != null) queryParams['specialization'] = specialization;
    if (country != null) queryParams['country'] = country;
    if (search != null) queryParams['search'] = search;

    final response = await _apiService.get(
      ApiConstants.mentors,
      queryParams: queryParams,
      requireAuth: false,
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final mentors = (data['mentors'] as List<dynamic>)
          .map((e) => MentorListItem.fromJson(e))
          .toList();

      final pagination = data['pagination'] as Map<String, dynamic>;

      return MentorsListResult.success(
        mentors: mentors,
        currentPage: pagination['current_page'] as int,
        lastPage: pagination['last_page'] as int,
        total: pagination['total'] as int,
      );
    }

    return MentorsListResult.error(
      message: response.message ?? 'Erreur lors du chargement des mentors',
    );
  }

  /// Récupère le détail d'un mentor
  Future<MentorDetailResult> getMentorDetail(int mentorId) async {
    final response = await _apiService.get(
      ApiConstants.mentorDetail(mentorId),
      requireAuth: false,
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final mentor = MentorModel.fromJson(data['mentor']);
      return MentorDetailResult.success(mentor: mentor);
    }

    return MentorDetailResult.error(
      message: response.message ?? 'Mentor non trouvé',
    );
  }

  /// Récupère le profil mentor de l'utilisateur connecté
  Future<MentorDetailResult> getMyProfile() async {
    final response = await _apiService.get(ApiConstants.mentorProfile);

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final mentor = MentorModel.fromJson(data['mentor_profile']);
      return MentorDetailResult.success(mentor: mentor);
    }

    return MentorDetailResult.error(
      message: response.message ?? 'Profil mentor non trouvé',
    );
  }

  /// Crée ou met à jour le profil mentor
  Future<MentorDetailResult> createOrUpdateProfile({
    String? bio,
    String? currentPosition,
    String? currentCompany,
    int? yearsOfExperience,
    String? specialization,
  }) async {
    final response = await _apiService.post(
      ApiConstants.mentorProfile,
      body: {
        if (bio != null) 'bio': bio,
        if (currentPosition != null) 'current_position': currentPosition,
        if (currentCompany != null) 'current_company': currentCompany,
        if (yearsOfExperience != null) 'years_of_experience': yearsOfExperience,
        if (specialization != null) 'specialization': specialization,
      },
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final mentor = MentorModel.fromJson(data['mentor_profile']);
      return MentorDetailResult.success(mentor: mentor);
    }

    return MentorDetailResult.error(
      message: response.message ?? 'Erreur lors de la mise à jour',
    );
  }

  /// Ajoute une étape au parcours
  Future<RoadmapStepResult> addRoadmapStep(RoadmapStep step) async {
    final response = await _apiService.post(
      ApiConstants.mentorRoadmapStep,
      body: step.toJson(),
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final newStep = RoadmapStep.fromJson(data['roadmap_step']);
      return RoadmapStepResult.success(step: newStep);
    }

    return RoadmapStepResult.error(
      message: response.message ?? 'Erreur lors de l\'ajout',
    );
  }

  /// Met à jour une étape
  Future<RoadmapStepResult> updateRoadmapStep(int stepId, RoadmapStep step) async {
    final response = await _apiService.put(
      ApiConstants.mentorRoadmapStepUpdate(stepId),
      body: step.toJson(),
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final updatedStep = RoadmapStep.fromJson(data['roadmap_step']);
      return RoadmapStepResult.success(step: updatedStep);
    }

    return RoadmapStepResult.error(
      message: response.message ?? 'Erreur lors de la mise à jour',
    );
  }

  /// Supprime une étape
  Future<bool> deleteRoadmapStep(int stepId) async {
    final response = await _apiService.delete(
      ApiConstants.mentorRoadmapStepUpdate(stepId),
    );
    return response.success;
  }

  /// Publie ou dépublie le profil
  Future<PublishResult> publish(bool publish) async {
    final response = await _apiService.put(
      ApiConstants.mentorPublish,
      body: {'publish': publish},
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      return PublishResult.success(isPublished: data['is_published'] as bool);
    }

    return PublishResult.error(
      message: response.message ?? 'Erreur lors de la publication',
    );
  }
}

/// Résultat de la liste des mentors
class MentorsListResult {
  final bool success;
  final List<MentorListItem>? mentors;
  final int? currentPage;
  final int? lastPage;
  final int? total;
  final String? message;

  MentorsListResult({
    required this.success,
    this.mentors,
    this.currentPage,
    this.lastPage,
    this.total,
    this.message,
  });

  factory MentorsListResult.success({
    required List<MentorListItem> mentors,
    required int currentPage,
    required int lastPage,
    required int total,
  }) {
    return MentorsListResult(
      success: true,
      mentors: mentors,
      currentPage: currentPage,
      lastPage: lastPage,
      total: total,
    );
  }

  factory MentorsListResult.error({required String message}) {
    return MentorsListResult(success: false, message: message);
  }

  bool get hasMore => currentPage != null && lastPage != null && currentPage! < lastPage!;
}

/// Résultat du détail d'un mentor
class MentorDetailResult {
  final bool success;
  final MentorModel? mentor;
  final String? message;

  MentorDetailResult({
    required this.success,
    this.mentor,
    this.message,
  });

  factory MentorDetailResult.success({required MentorModel mentor}) {
    return MentorDetailResult(success: true, mentor: mentor);
  }

  factory MentorDetailResult.error({required String message}) {
    return MentorDetailResult(success: false, message: message);
  }
}

/// Résultat d'une opération sur une étape
class RoadmapStepResult {
  final bool success;
  final RoadmapStep? step;
  final String? message;

  RoadmapStepResult({
    required this.success,
    this.step,
    this.message,
  });

  factory RoadmapStepResult.success({required RoadmapStep step}) {
    return RoadmapStepResult(success: true, step: step);
  }

  factory RoadmapStepResult.error({required String message}) {
    return RoadmapStepResult(success: false, message: message);
  }
}

/// Résultat de publication
class PublishResult {
  final bool success;
  final bool? isPublished;
  final String? message;

  PublishResult({
    required this.success,
    this.isPublished,
    this.message,
  });

  factory PublishResult.success({required bool isPublished}) {
    return PublishResult(success: true, isPublished: isPublished);
  }

  factory PublishResult.error({required String message}) {
    return PublishResult(success: false, message: message);
  }
}
