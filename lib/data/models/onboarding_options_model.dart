class OnboardingOptionsModel {
  final Map<String, String> countries;
  final List<String> educationLevels;
  final List<String> situations;

  const OnboardingOptionsModel({
    required this.countries,
    required this.educationLevels,
    required this.situations,
  });

  factory OnboardingOptionsModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return OnboardingOptionsModel(
      countries: Map<String, String>.from(
        json['countries'] ?? {},
      ),
      educationLevels: List<String>.from(
        json['education_levels'] ?? [],
      ),
      situations: List<String>.from(
        json['situations'] ?? [],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'countries': countries,
      'education_levels': educationLevels,
      'situations': situations,
    };
  }
}

class OnboardingProfileModel {
  final String birthDate;
  final String country;
  final String city;
  final String phone;
  final String educationLevel;
  final String currentSituation;
  final String? currentSituationOther;
  final List<String> interests;
  final List<String> goals;
  final String howFoundUs;
  final String? howFoundUsOther;

  const OnboardingProfileModel({
    required this.birthDate,
    required this.country,
    required this.city,
    required this.phone,
    required this.educationLevel,
    required this.currentSituation,
    this.currentSituationOther,
    required this.interests,
    required this.goals,
    required this.howFoundUs,
    this.howFoundUsOther,
  });

  Map<String, dynamic> toJson() {
    return {
      'birth_date': birthDate,
      'country': country,
      'city': city,
      'phone': phone,
      'education_level': educationLevel,
      'current_situation': currentSituation,
      'current_situation_other': currentSituationOther,
      'interests': interests,
      'goals': goals,
      'how_found_us': howFoundUs,
      'how_found_us_other': howFoundUsOther,
    };
  }
}