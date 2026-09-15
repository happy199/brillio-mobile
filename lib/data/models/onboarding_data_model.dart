/// Données saisies par l'utilisateur pendant l'onboarding
class OnboardingDataModel {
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

  OnboardingDataModel({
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
      if (currentSituationOther != null)
        'current_situation_other': currentSituationOther,
      'interests': interests,
      'goals': goals,
      'how_found_us': howFoundUs,
      if (howFoundUsOther != null)
        'how_found_us_other': howFoundUsOther,
    };
  }
}