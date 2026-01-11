/// Modèle pour les documents académiques
class AcademicDocument {
  final int id;
  final int userId;
  final String documentType;
  final String filePath;
  final String fileName;
  final int fileSize;
  final String? mimeType;
  final String? academicYear;
  final String? gradeLevel;
  final DateTime? uploadedAt;
  final DateTime createdAt;

  AcademicDocument({
    required this.id,
    required this.userId,
    required this.documentType,
    required this.filePath,
    required this.fileName,
    required this.fileSize,
    this.mimeType,
    this.academicYear,
    this.gradeLevel,
    this.uploadedAt,
    required this.createdAt,
  });

  factory AcademicDocument.fromJson(Map<String, dynamic> json) {
    return AcademicDocument(
      id: json['id'],
      userId: json['user_id'],
      documentType: json['document_type'],
      filePath: json['file_path'],
      fileName: json['file_name'],
      fileSize: json['file_size'],
      mimeType: json['mime_type'],
      academicYear: json['academic_year'],
      gradeLevel: json['grade_level'],
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'document_type': documentType,
      'file_path': filePath,
      'file_name': fileName,
      'file_size': fileSize,
      'mime_type': mimeType,
      'academic_year': academicYear,
      'grade_level': gradeLevel,
      'uploaded_at': uploadedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Formatte la taille du fichier pour l'affichage
  String get formattedSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Résultat de récupération des documents
class DocumentsResult {
  final bool success;
  final String? message;
  final List<AcademicDocument>? documents;

  DocumentsResult({
    required this.success,
    this.message,
    this.documents,
  });
}

/// Résultat d'upload de document
class UploadResult {
  final bool success;
  final String? message;
  final AcademicDocument? document;

  UploadResult({
    required this.success,
    this.message,
    this.document,
  });
}

/// Résultat de suppression
class DeleteResult {
  final bool success;
  final String? message;

  DeleteResult({
    required this.success,
    this.message,
  });
}
