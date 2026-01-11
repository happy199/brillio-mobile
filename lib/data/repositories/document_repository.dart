import 'dart:io';
import '../models/document_model.dart';
import '../services/api_service.dart';

/// Repository pour la gestion des documents académiques
class DocumentRepository {
  final ApiService _apiService;

  DocumentRepository(this._apiService);

  /// Récupère la liste des documents de l'utilisateur
  Future<DocumentsResult> getDocuments() async {
    try {
      final response = await _apiService.get('/documents');

      if (response['success'] == true) {
        final List<dynamic> data = response['data'] ?? [];
        final documents = data
            .map((json) => AcademicDocument.fromJson(json))
            .toList();

        return DocumentsResult(
          success: true,
          documents: documents,
        );
      }

      return DocumentsResult(
        success: false,
        message: response['message'] ?? 'Erreur lors du chargement',
      );
    } catch (e) {
      return DocumentsResult(
        success: false,
        message: 'Erreur de connexion: $e',
      );
    }
  }

  /// Téléverse un nouveau document
  Future<UploadResult> uploadDocument({
    required File file,
    required String documentType,
    String? academicYear,
    String? gradeLevel,
  }) async {
    try {
      final response = await _apiService.uploadFile(
        '/documents',
        file,
        fieldName: 'document',
        additionalFields: {
          'document_type': documentType,
          if (academicYear != null) 'academic_year': academicYear,
          if (gradeLevel != null) 'grade_level': gradeLevel,
        },
      );

      if (response['success'] == true) {
        return UploadResult(
          success: true,
          message: response['message'],
          document: response['data'] != null
              ? AcademicDocument.fromJson(response['data'])
              : null,
        );
      }

      return UploadResult(
        success: false,
        message: response['message'] ?? 'Erreur lors du téléversement',
      );
    } catch (e) {
      return UploadResult(
        success: false,
        message: 'Erreur de connexion: $e',
      );
    }
  }

  /// Supprime un document
  Future<DeleteResult> deleteDocument(int documentId) async {
    try {
      final response = await _apiService.delete('/documents/$documentId');

      return DeleteResult(
        success: response['success'] == true,
        message: response['message'],
      );
    } catch (e) {
      return DeleteResult(
        success: false,
        message: 'Erreur de connexion: $e',
      );
    }
  }
}
