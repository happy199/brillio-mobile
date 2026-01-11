/// Modèle représentant un mentor complet avec sa roadmap
class MentorModel {
  final int id;
  final MentorUser user;
  final String? bio;
  final String? currentPosition;
  final String? currentCompany;
  final String? specialization;
  final String? specializationLabel;
  final int? yearsOfExperience;
  final bool isPublished;
  final bool isComplete;
  final List<RoadmapStep> roadmap;
  final String createdAt;
  final String updatedAt;

  MentorModel({
    required this.id,
    required this.user,
    this.bio,
    this.currentPosition,
    this.currentCompany,
    this.specialization,
    this.specializationLabel,
    this.yearsOfExperience,
    required this.isPublished,
    required this.isComplete,
    required this.roadmap,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MentorModel.fromJson(Map<String, dynamic> json) {
    return MentorModel(
      id: json['id'] as int,
      user: MentorUser.fromJson(json['user']),
      bio: json['bio'] as String?,
      currentPosition: json['current_position'] as String?,
      currentCompany: json['current_company'] as String?,
      specialization: json['specialization'] as String?,
      specializationLabel: json['specialization_label'] as String?,
      yearsOfExperience: json['years_of_experience'] as int?,
      isPublished: json['is_published'] as bool? ?? false,
      isComplete: json['is_complete'] as bool? ?? false,
      roadmap: (json['roadmap'] as List<dynamic>?)
              ?.map((e) => RoadmapStep.fromJson(e))
              .toList() ??
          [],
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }
}

/// Modèle simplifié pour la liste des mentors
class MentorListItem {
  final int id;
  final MentorUser user;
  final String? currentPosition;
  final String? currentCompany;
  final String? specialization;
  final String? specializationLabel;
  final int? yearsOfExperience;
  final int roadmapStepsCount;

  MentorListItem({
    required this.id,
    required this.user,
    this.currentPosition,
    this.currentCompany,
    this.specialization,
    this.specializationLabel,
    this.yearsOfExperience,
    required this.roadmapStepsCount,
  });

  factory MentorListItem.fromJson(Map<String, dynamic> json) {
    return MentorListItem(
      id: json['id'] as int,
      user: MentorUser.fromJson(json['user']),
      currentPosition: json['current_position'] as String?,
      currentCompany: json['current_company'] as String?,
      specialization: json['specialization'] as String?,
      specializationLabel: json['specialization_label'] as String?,
      yearsOfExperience: json['years_of_experience'] as int?,
      roadmapStepsCount: json['roadmap_steps_count'] as int? ?? 0,
    );
  }
}

/// Utilisateur associé au mentor
class MentorUser {
  final int id;
  final String name;
  final String? email;
  final String? profilePhotoUrl;
  final String? linkedinUrl;
  final String? country;
  final String? city;

  MentorUser({
    required this.id,
    required this.name,
    this.email,
    this.profilePhotoUrl,
    this.linkedinUrl,
    this.country,
    this.city,
  });

  factory MentorUser.fromJson(Map<String, dynamic> json) {
    return MentorUser(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      linkedinUrl: json['linkedin_url'] as String?,
      country: json['country'] as String?,
      city: json['city'] as String?,
    );
  }
}

/// Étape du parcours d'un mentor
class RoadmapStep {
  final int id;
  final String stepType;
  final String stepTypeLabel;
  final String title;
  final String? institutionCompany;
  final String? location;
  final String? startDate;
  final String? endDate;
  final String? duration;
  final bool isOngoing;
  final String? description;
  final int position;

  RoadmapStep({
    required this.id,
    required this.stepType,
    required this.stepTypeLabel,
    required this.title,
    this.institutionCompany,
    this.location,
    this.startDate,
    this.endDate,
    this.duration,
    required this.isOngoing,
    this.description,
    required this.position,
  });

  factory RoadmapStep.fromJson(Map<String, dynamic> json) {
    return RoadmapStep(
      id: json['id'] as int,
      stepType: json['step_type'] as String,
      stepTypeLabel: json['step_type_label'] as String,
      title: json['title'] as String,
      institutionCompany: json['institution_company'] as String?,
      location: json['location'] as String?,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      duration: json['duration'] as String?,
      isOngoing: json['is_ongoing'] as bool? ?? false,
      description: json['description'] as String?,
      position: json['position'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'step_type': stepType,
      'title': title,
      'institution_company': institutionCompany,
      'location': location,
      'start_date': startDate,
      'end_date': endDate,
      'description': description,
      'position': position,
    };
  }
}
