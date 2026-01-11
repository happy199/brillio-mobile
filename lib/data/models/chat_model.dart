/// Modèle représentant une conversation de chat
class ConversationModel {
  final int id;
  final String? title;
  final String createdAt;
  final String updatedAt;
  final int? messagesCount;

  ConversationModel({
    required this.id,
    this.title,
    required this.createdAt,
    required this.updatedAt,
    this.messagesCount,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] as int,
      title: json['title'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      messagesCount: json['messages_count'] as int?,
    );
  }
}

/// Modèle représentant un message de chat
class ChatMessageModel {
  final int id;
  final String role;
  final String content;
  final String createdAt;
  final bool isLoading;

  ChatMessageModel({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.isLoading = false,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as int,
      role: json['role'] as String,
      content: json['content'] as String,
      createdAt: json['created_at'] as String,
    );
  }

  bool get isFromUser => role == 'user';
  bool get isFromAssistant => role == 'assistant';

  /// Crée un message temporaire de chargement
  static ChatMessageModel loading() {
    return ChatMessageModel(
      id: -1,
      role: 'assistant',
      content: '',
      createdAt: DateTime.now().toIso8601String(),
      isLoading: true,
    );
  }

  /// Crée un message utilisateur temporaire
  static ChatMessageModel userMessage(String content) {
    return ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch,
      role: 'user',
      content: content,
      createdAt: DateTime.now().toIso8601String(),
    );
  }
}
