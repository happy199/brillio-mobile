import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';

/// Service de base pour les appels API
class ApiService {
  final http.Client _client = http.Client();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  String _baseUrl = ApiConstants.baseUrl;

  /// Configure l'URL de base (pour iOS/Android/Prod)
  void setBaseUrl(String url) {
    _baseUrl = url;
  }

  /// Récupère le token stocké
  Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }

  /// Stocke le token
  Future<void> setToken(String token) async {
    await _storage.write(key: AppConstants.tokenKey, value: token);
  }

  /// Supprime le token
  Future<void> removeToken() async {
    await _storage.delete(key: AppConstants.tokenKey);
  }

  /// Construit les headers avec token si disponible
  Future<Map<String, String>> _buildHeaders({bool requireAuth = true}) async {
    final headers = Map<String, String>.from(ApiConstants.headers);

    if (requireAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  /// Requête GET
  Future<ApiResponse> get(
    String endpoint, {
    Map<String, String>? queryParams,
    bool requireAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint').replace(
        queryParameters: queryParams,
      );
      final headers = await _buildHeaders(requireAuth: requireAuth);

      final response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConstants.connectTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  /// Requête POST
  Future<ApiResponse> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final headers = await _buildHeaders(requireAuth: requireAuth);

      final response = await _client
          .post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConstants.connectTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  /// Requête PUT
  Future<ApiResponse> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final headers = await _buildHeaders(requireAuth: requireAuth);

      final response = await _client
          .put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConstants.connectTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  /// Requête DELETE
  Future<ApiResponse> delete(
    String endpoint, {
    bool requireAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final headers = await _buildHeaders(requireAuth: requireAuth);

      final response = await _client
          .delete(uri, headers: headers)
          .timeout(ApiConstants.connectTimeout);

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse.error(_handleError(e));
    }
  }

  /// Upload de fichier avec multipart (retourne Map pour compatibilité)
  Future<Map<String, dynamic>> uploadFile(
    String endpoint,
    File file, {
    String fieldName = 'file',
    Map<String, String>? additionalFields,
    bool requireAuth = true,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint');
      final token = await getToken();

      final request = http.MultipartRequest('POST', uri);

      if (requireAuth && token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Ajouter le fichier
      request.files.add(await http.MultipartFile.fromPath(
        fieldName,
        file.path,
      ));

      // Ajouter les champs supplémentaires
      if (additionalFields != null) {
        request.fields.addAll(additionalFields);
      }

      final streamedResponse =
          await request.send().timeout(ApiConstants.receiveTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return {
        'success': response.statusCode >= 200 && response.statusCode < 300,
        'data': body['data'],
        'message': body['message'],
        'errors': body['errors'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Gère la réponse HTTP
  ApiResponse _handleResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse.success(
          data: body['data'],
          message: body['message'] as String?,
        );
      } else {
        return ApiResponse.error(
          body['message'] as String? ?? 'Une erreur est survenue',
          statusCode: response.statusCode,
          errors: body['errors'] as Map<String, dynamic>?,
        );
      }
    } catch (e) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse.success();
      }
      return ApiResponse.error(
        'Erreur de parsing de la réponse',
        statusCode: response.statusCode,
      );
    }
  }

  /// Gère les erreurs de connexion
  String _handleError(dynamic error) {
    if (error is SocketException) {
      return 'Impossible de se connecter au serveur. Vérifiez votre connexion internet.';
    } else if (error is http.ClientException) {
      return 'Erreur de connexion au serveur.';
    } else if (error.toString().contains('TimeoutException')) {
      return 'La requête a pris trop de temps. Réessayez.';
    }
    return 'Une erreur inattendue est survenue.';
  }
}

/// Classe représentant une réponse API
class ApiResponse {
  final bool success;
  final dynamic data;
  final String? message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
    this.errors,
  });

  factory ApiResponse.success({dynamic data, String? message}) {
    return ApiResponse(
      success: true,
      data: data,
      message: message,
    );
  }

  factory ApiResponse.error(
    String message, {
    int? statusCode,
    Map<String, dynamic>? errors,
  }) {
    return ApiResponse(
      success: false,
      message: message,
      statusCode: statusCode,
      errors: errors,
    );
  }

  bool get isUnauthorized => statusCode == 401;
}
