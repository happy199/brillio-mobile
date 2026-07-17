import 'dart:io';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../../core/constants/api_constants.dart';

/// Repository pour l'authentification
class AuthRepository {
  final ApiService _apiService;

  AuthRepository(this._apiService);

  /// Inscription d'un nouvel utilisateur
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String userType,
    String? phone,
    String? dateOfBirth,
    String? country,
    String? city,
  }) async {
    final response = await _apiService.post(
      ApiConstants.register,
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'user_type': userType,
        if (phone != null) 'phone': phone,
        if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
        if (country != null) 'country': country,
        if (city != null) 'city': city,
      },
      requireAuth: false,
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user']);

      // Stocker le token
      await _apiService.setToken(token);

      return AuthResult.success(user: user, token: token);
    }

    return AuthResult.error(
      message: response.message ?? 'Erreur lors de l\'inscription',
      errors: response.errors,
    );
  }

  /// Connexion d'un utilisateur existant
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      ApiConstants.login,
      body: {
        'email': email,
        'password': password,
      },
      requireAuth: false,
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user']);

      // Stocker le token
      await _apiService.setToken(token);

      return AuthResult.success(user: user, token: token);
    }

    return AuthResult.error(
      message: response.message ?? 'Email ou mot de passe incorrect',
    );
  }

  /// Déconnexion
  Future<bool> logout() async {
    final response = await _apiService.post(ApiConstants.logout);
    await _apiService.removeToken();
    return response.success;
  }

  /// Récupère le profil utilisateur connecté
  Future<AuthResult> getUser() async {
    final response = await _apiService.get(ApiConstants.user);

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user']);
      return AuthResult.success(user: user);
    }

    if (response.isUnauthorized) {
      await _apiService.removeToken();
      return AuthResult.error(message: 'Session expirée');
    }

    return AuthResult.error(
      message: response.message ?? 'Erreur lors de la récupération du profil',
    );
  }

  /// Met à jour le profil
  Future<AuthResult> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? dateOfBirth,
    String? country,
    String? city,
    String? linkedinUrl,
    String? password,
    String? passwordConfirmation,
  }) async {
    final body = <String, String>{};

    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (phone != null) body['phone'] = phone;
    if (dateOfBirth != null) body['date_of_birth'] = dateOfBirth;
    if (country != null) body['country'] = country;
    if (city != null) body['city'] = city;
    if (linkedinUrl != null) body['linkedin_url'] = linkedinUrl;
    if (password != null) {
      body['password'] = password;

      if (passwordConfirmation != null) {
        body['password_confirmation'] = passwordConfirmation;
      }
    }
   
    final response = await _apiService.put(
      ApiConstants.updateProfile,
      body: body,
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user']);
      return AuthResult.success(user: user);
    }

    return AuthResult.error(
      message: response.message ?? 'Erreur lors de la mise à jour',
      errors: response.errors,
    );
  }


    Future<AuthResult> updateProfilePhoto(File image) async {

    final response = await _apiService.uploadFile(
      ApiConstants.updateProfilePhoto,
      image,
      fieldName: 'profile_photo',
    );


    if (response['success'] == true) {
      return AuthResult.success();
    }
    
    return AuthResult.error(
      message: response['message'] ?? 'Erreur lors de l\'upload',
    );
  }

  /// Vérifie si l'utilisateur est connecté
  Future<bool> isLoggedIn() async {
    final token = await _apiService.getToken();
    return token != null && token.isNotEmpty;
  }
}

/// Résultat d'une opération d'authentification
class AuthResult {
  final bool success;
  final UserModel? user;
  final String? token;
  final String? message;
  final Map<String, dynamic>? errors;

  AuthResult({
    required this.success,
    this.user,
    this.token,
    this.message,
    this.errors,
  });

  factory AuthResult.success({UserModel? user, String? token}) {
    return AuthResult(success: true, user: user, token: token);
  }

  factory AuthResult.error({String? message, Map<String, dynamic>? errors}) {
    return AuthResult(success: false, message: message, errors: errors);
  }
}
