/// Configuration des URLs et constantes API
class ApiConstants {
  // Empêcher l'instanciation
  ApiConstants._();

  /// URL de base de l'API - à modifier selon l'environnement
  /// En développement local (émulateur Android): 10.0.2.2
  /// En développement local (iOS simulator): localhost
  /// En production: votre domaine
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  /// URL alternative pour iOS simulator
  static const String baseUrlIOS = 'http://localhost:8000/api/v1';

  /// URL de production (à configurer)
  static const String baseUrlProd = 'https://api.brillio.com/api/v1';

  // ============ ENDPOINTS AUTH ============
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String user = '/auth/user';
  static const String updateProfile = '/auth/profile';
  static const String uploadPhoto = '/auth/upload-photo';
  static const String updateProfilePhoto = '/profile/photo';

  // ============ ENDPOINTS PERSONALITY ============
  static const String personalityQuestions = '/personality/questions';
  static const String personalitySubmit = '/personality/submit';
  static const String personalityStatus = '/personality/status';
  static const String personalityResult = '/personality/result';

  // ============ ENDPOINTS CHAT ============
  static const String chatConversations = '/chat/conversations';
  static const String chatSend = '/chat/send';
  static String chatMessages(int conversationId) =>
      '/chat/conversations/$conversationId/messages';
  static String chatDelete(int conversationId) =>
      '/chat/conversations/$conversationId';

  // ============ ENDPOINTS MENTORS ============
  static const String mentors = '/mentors';
  static String mentorDetail(int id) => '/mentors/$id';
  static const String mentorProfile = '/mentor/profile';
  static const String mentorPublish = '/mentor/publish';
  static const String mentorRoadmapStep = '/mentor/roadmap/step';
  static String mentorRoadmapStepUpdate(int stepId) =>
      '/mentor/roadmap/step/$stepId';
  static const String specializations = '/specializations';

  // ============ ENDPOINTS DOCUMENTS ============
  static const String academicDocuments = '/academic/documents';
  static const String academicUpload = '/academic/upload';
  static String academicDocument(int id) => '/academic/documents/$id';
  static String academicDownload(int id) => '/academic/documents/$id/download';
  static const String documentTypes = '/document-types';

  // ============ TIMEOUTS ============
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ============ HEADERS ============
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  static Map<String, String> authHeaders(String token) => {
        ...headers,
        'Authorization': 'Bearer $token',
      };
}
