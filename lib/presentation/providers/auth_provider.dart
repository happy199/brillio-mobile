import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/api_service.dart';

/// Provider pour l'authentification et la gestion de l'utilisateur
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  UserModel? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;

  AuthProvider(ApiService apiService)
      : _authRepository = AuthRepository(apiService);

  // Getters
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isLoggedIn => _user != null;
  String? get error => _error;

  /// Initialise l'authentification au démarrage
  Future<void> initialize() async {
    if (_isInitialized) return;

    _isLoading = true;
    notifyListeners();

    final isLoggedIn = await _authRepository.isLoggedIn();

    if (isLoggedIn) {
      final result = await _authRepository.getUser();
      if (result.success) {
        _user = result.user;
      }
    }

    _isInitialized = true;
    _isLoading = false;
    notifyListeners();
  }

  /// Inscription
  Future<bool> register({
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
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authRepository.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      userType: userType,
      phone: phone,
      dateOfBirth: dateOfBirth,
      country: country,
      city: city,
    );

    _isLoading = false;

    if (result.success) {
      _user = result.user;
      notifyListeners();
      return true;
    } else {
      _error = result.message;
      notifyListeners();
      return false;
    }
  }

  /// Connexion
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authRepository.login(
      email: email,
      password: password,
    );

    _isLoading = false;

    if (result.success) {
      _user = result.user;
      notifyListeners();
      return true;
    } else {
      _error = result.message;
      notifyListeners();
      return false;
    }
  }

  /// Déconnexion
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authRepository.logout();

    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Rafraîchit les données utilisateur
  Future<void> refreshUser() async {
    final result = await _authRepository.getUser();

    if (result.success) {
      _user = result.user;
      notifyListeners();
    }
  }

  /// Met à jour le profil
  Future<bool> updateProfile({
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
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authRepository.updateProfile(
      name: name,
      email: email,
      phone: phone,
      dateOfBirth: dateOfBirth,
      country: country,
      city: city,
      linkedinUrl: linkedinUrl,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    _isLoading = false;

    if (result.success) {
      _user = result.user;
      notifyListeners();
      return true;
    } else {
      _error = result.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfilePhoto(File image) async {
    final result = await _authRepository.updateProfilePhoto(image);

    if (result.success) {
      return true;
    }

    _error = result.message;
    notifyListeners();

    return false;
  }

  /// Efface l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
