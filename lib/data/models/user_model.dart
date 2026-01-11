/// Modèle représentant un utilisateur
class UserModel {
  final int id;
  final String name;
  final String email;
  final String userType;
  final String? phone;
  final String? dateOfBirth;
  final String? country;
  final String? city;
  final String? profilePhotoUrl;
  final String? linkedinUrl;
  final String? emailVerifiedAt;
  final String createdAt;
  final PersonalityTestInfo? personalityTest;
  final MentorProfileInfo? mentorProfile;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.userType,
    this.phone,
    this.dateOfBirth,
    this.country,
    this.city,
    this.profilePhotoUrl,
    this.linkedinUrl,
    this.emailVerifiedAt,
    required this.createdAt,
    this.personalityTest,
    this.mentorProfile,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      userType: json['user_type'] as String,
      phone: json['phone'] as String?,
      dateOfBirth: json['date_of_birth'] as String?,
      country: json['country'] as String?,
      city: json['city'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      linkedinUrl: json['linkedin_url'] as String?,
      emailVerifiedAt: json['email_verified_at'] as String?,
      createdAt: json['created_at'] as String,
      personalityTest: json['personality_test'] != null
          ? PersonalityTestInfo.fromJson(json['personality_test'])
          : null,
      mentorProfile: json['mentor_profile'] != null
          ? MentorProfileInfo.fromJson(json['mentor_profile'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'user_type': userType,
      'phone': phone,
      'date_of_birth': dateOfBirth,
      'country': country,
      'city': city,
      'profile_photo_url': profilePhotoUrl,
      'linkedin_url': linkedinUrl,
      'email_verified_at': emailVerifiedAt,
      'created_at': createdAt,
      'personality_test': personalityTest?.toJson(),
      'mentor_profile': mentorProfile?.toJson(),
    };
  }

  bool get isJeune => userType == 'jeune';
  bool get isMentor => userType == 'mentor';
  bool get hasCompletedPersonalityTest => personalityTest != null;

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? userType,
    String? phone,
    String? dateOfBirth,
    String? country,
    String? city,
    String? profilePhotoUrl,
    String? linkedinUrl,
    String? emailVerifiedAt,
    String? createdAt,
    PersonalityTestInfo? personalityTest,
    MentorProfileInfo? mentorProfile,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      userType: userType ?? this.userType,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      country: country ?? this.country,
      city: city ?? this.city,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      personalityTest: personalityTest ?? this.personalityTest,
      mentorProfile: mentorProfile ?? this.mentorProfile,
    );
  }
}

/// Info minimale sur le test de personnalité
class PersonalityTestInfo {
  final String type;
  final String label;
  final String? completedAt;

  PersonalityTestInfo({
    required this.type,
    required this.label,
    this.completedAt,
  });

  factory PersonalityTestInfo.fromJson(Map<String, dynamic> json) {
    return PersonalityTestInfo(
      type: json['type'] as String,
      label: json['label'] as String,
      completedAt: json['completed_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'label': label,
      'completed_at': completedAt,
    };
  }
}

/// Info minimale sur le profil mentor
class MentorProfileInfo {
  final int id;
  final bool isPublished;
  final String? specialization;

  MentorProfileInfo({
    required this.id,
    required this.isPublished,
    this.specialization,
  });

  factory MentorProfileInfo.fromJson(Map<String, dynamic> json) {
    return MentorProfileInfo(
      id: json['id'] as int,
      isPublished: json['is_published'] as bool,
      specialization: json['specialization'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'is_published': isPublished,
      'specialization': specialization,
    };
  }
}
