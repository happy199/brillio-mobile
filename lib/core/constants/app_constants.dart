/// Constantes générales de l'application
class AppConstants {
  AppConstants._();

  /// Nom de l'application
  static const String appName = 'Brillio';

  /// Version de l'application
  static const String appVersion = '1.0.0';

  /// Clé de stockage du token
  static const String tokenKey = 'auth_token';

  /// Clé de stockage des données utilisateur
  static const String userKey = 'user_data';

  /// Types d'utilisateurs
  static const String userTypeJeune = 'jeune';
  static const String userTypeMentor = 'mentor';

  /// Types d'étapes roadmap
  static const String stepTypeEducation = 'education';
  static const String stepTypeWork = 'work';
  static const String stepTypeCertification = 'certification';
  static const String stepTypeAchievement = 'achievement';

  /// Types de documents académiques
  static const String docTypeBulletin = 'bulletin';
  static const String docTypeReleveNotes = 'releve_notes';
  static const String docTypeDiplome = 'diplome';
  static const String docTypeAutre = 'autre';

  /// Taille maximale de fichier (5 Mo)
  static const int maxFileSizeBytes = 5 * 1024 * 1024;

  /// Extensions de fichiers autorisées
  static const List<String> allowedDocumentExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'doc',
    'docx'
  ];

  /// Extensions d'images autorisées
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp'
  ];

  /// Nombre maximum de messages à charger dans le contexte du chat
  static const int maxChatContextMessages = 10;

  /// Pays africains (pour les sélecteurs)
  static const List<String> africanCountries = [
    'Algérie',
    'Bénin',
    'Burkina Faso',
    'Cameroun',
    'Côte d\'Ivoire',
    'Égypte',
    'Gabon',
    'Ghana',
    'Guinée',
    'Kenya',
    'Madagascar',
    'Mali',
    'Maroc',
    'Maurice',
    'Niger',
    'Nigeria',
    'RDC',
    'Rwanda',
    'Sénégal',
    'Afrique du Sud',
    'Tanzanie',
    'Togo',
    'Tunisie',
    'Ouganda',
  ];

  /// Spécialisations disponibles pour les mentors
  static const Map<String, String> specializations = {
    'tech': 'Technologie & IT',
    'finance': 'Finance & Banque',
    'health': 'Santé & Médecine',
    'education': 'Éducation',
    'engineering': 'Ingénierie',
    'business': 'Business & Entrepreneuriat',
    'law': 'Droit',
    'arts': 'Arts & Créativité',
    'science': 'Sciences',
    'agriculture': 'Agriculture',
    'other': 'Autre',
  };

  /// Labels des types d'étapes
  static const Map<String, String> stepTypeLabels = {
    stepTypeEducation: 'Formation',
    stepTypeWork: 'Expérience professionnelle',
    stepTypeCertification: 'Certification',
    stepTypeAchievement: 'Accomplissement',
  };

  /// Labels des types de documents
  static const Map<String, String> documentTypeLabels = {
    docTypeBulletin: 'Bulletin scolaire',
    docTypeReleveNotes: 'Relevé de notes',
    docTypeDiplome: 'Diplôme',
    docTypeAutre: 'Autre document',
  };
}
