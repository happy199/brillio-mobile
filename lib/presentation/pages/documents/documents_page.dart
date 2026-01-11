import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/document_model.dart';
import '../../../data/repositories/document_repository.dart';
import '../../../data/services/api_service.dart';

/// Page de gestion des documents académiques
class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  late final DocumentRepository _repository;
  List<AcademicDocument> _documents = [];
  bool _isLoading = true;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _repository = DocumentRepository(ApiService());
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() => _isLoading = true);

    final result = await _repository.getDocuments();

    setState(() {
      _isLoading = false;
      if (result.success) {
        _documents = result.documents ?? [];
      }
    });
  }

  Future<void> _uploadDocument() async {
    // Sélectionner un fichier
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result == null || result.files.isEmpty) return;

    final file = File(result.files.first.path!);
    final fileName = result.files.first.name;

    // Afficher le dialog de détails
    final details = await _showUploadDialog(fileName);
    if (details == null) return;

    setState(() => _isUploading = true);

    final uploadResult = await _repository.uploadDocument(
      file: file,
      documentType: details['type']!,
      academicYear: details['year'],
      gradeLevel: details['level'],
    );

    setState(() => _isUploading = false);

    if (uploadResult.success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document téléversé avec succès'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      _loadDocuments();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uploadResult.message ?? 'Erreur lors du téléversement'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  Future<Map<String, String?>?> _showUploadDialog(String fileName) async {
    String? selectedType = 'bulletin';
    String? academicYear;
    String? gradeLevel;

    return showDialog<Map<String, String?>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Détails du document'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fileName,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),

              // Type de document
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type de document',
                ),
                items: const [
                  DropdownMenuItem(value: 'bulletin', child: Text('Bulletin scolaire')),
                  DropdownMenuItem(value: 'releve_notes', child: Text('Relevé de notes')),
                  DropdownMenuItem(value: 'diplome', child: Text('Diplôme')),
                  DropdownMenuItem(value: 'autre', child: Text('Autre')),
                ],
                onChanged: (value) {
                  setDialogState(() => selectedType = value);
                },
              ),
              const SizedBox(height: 16),

              // Année scolaire
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Année scolaire',
                  hintText: 'Ex: 2023-2024',
                ),
                onChanged: (value) => academicYear = value,
              ),
              const SizedBox(height: 16),

              // Niveau
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Niveau / Classe',
                  hintText: 'Ex: Terminale S',
                ),
                onChanged: (value) => gradeLevel = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop({
                  'type': selectedType,
                  'year': academicYear,
                  'level': gradeLevel,
                });
              },
              child: const Text('Téléverser'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteDocument(AcademicDocument doc) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le document ?'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${doc.fileName}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await _repository.deleteDocument(doc.id);

    if (result.success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document supprimé'),
          backgroundColor: AppTheme.successColor,
        ),
      );
      _loadDocuments();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Erreur lors de la suppression'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes documents'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isUploading ? null : _uploadDocument,
        icon: _isUploading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.upload_file),
        label: Text(_isUploading ? 'Envoi...' : 'Ajouter'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_documents.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadDocuments,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _documents.length,
        itemBuilder: (context, index) {
          return _DocumentCard(
            document: _documents[index],
            onDelete: () => _deleteDocument(_documents[index]),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open,
                size: 48,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Aucun document',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Téléverse tes bulletins, relevés de notes et diplômes pour mieux personnaliser ton orientation.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _uploadDocument,
              icon: const Icon(Icons.upload_file),
              label: const Text('Ajouter un document'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  final AcademicDocument document;
  final VoidCallback onDelete;

  const _DocumentCard({
    required this.document,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _getTypeColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getTypeIcon(),
            color: _getTypeColor(),
          ),
        ),
        title: Text(
          document.fileName,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(_getTypeLabel()),
            if (document.academicYear != null || document.gradeLevel != null)
              Text(
                [document.academicYear, document.gradeLevel]
                    .where((e) => e != null)
                    .join(' - '),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: AppTheme.errorColor, size: 20),
                  SizedBox(width: 8),
                  Text('Supprimer', style: TextStyle(color: AppTheme.errorColor)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'delete') {
              onDelete();
            }
          },
        ),
      ),
    );
  }

  Color _getTypeColor() {
    switch (document.documentType) {
      case 'bulletin':
        return Colors.blue;
      case 'releve_notes':
        return Colors.green;
      case 'diplome':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon() {
    switch (document.documentType) {
      case 'bulletin':
        return Icons.description;
      case 'releve_notes':
        return Icons.list_alt;
      case 'diplome':
        return Icons.school;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _getTypeLabel() {
    switch (document.documentType) {
      case 'bulletin':
        return 'Bulletin scolaire';
      case 'releve_notes':
        return 'Relevé de notes';
      case 'diplome':
        return 'Diplôme';
      default:
        return 'Autre document';
    }
  }
}
