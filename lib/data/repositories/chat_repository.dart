import '../models/chat_model.dart';
import '../services/api_service.dart';
import '../../core/constants/api_constants.dart';

/// Repository pour le chatbot IA
class ChatRepository {
  final ApiService _apiService;

  ChatRepository(this._apiService);

  /// Récupère la liste des conversations
  Future<ConversationsResult> getConversations({int limit = 20}) async {
    final response = await _apiService.get(
      ApiConstants.chatConversations,
      queryParams: {'limit': limit.toString()},
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final conversations = (data['conversations'] as List<dynamic>)
          .map((e) => ConversationModel.fromJson(e))
          .toList();

      return ConversationsResult.success(conversations: conversations);
    }

    return ConversationsResult.error(
      message: response.message ?? 'Erreur lors du chargement des conversations',
    );
  }

  /// Crée une nouvelle conversation
  Future<CreateConversationResult> createConversation({String? title}) async {
    final response = await _apiService.post(
      ApiConstants.chatConversations,
      body: title != null ? {'title': title} : null,
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final conversation = ConversationModel.fromJson(data['conversation']);
      return CreateConversationResult.success(conversation: conversation);
    }

    return CreateConversationResult.error(
      message: response.message ?? 'Erreur lors de la création',
    );
  }

  /// Récupère les messages d'une conversation
  Future<MessagesResult> getMessages(int conversationId, {int limit = 50}) async {
    final response = await _apiService.get(
      ApiConstants.chatMessages(conversationId),
      queryParams: {'limit': limit.toString()},
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final messages = (data['messages'] as List<dynamic>)
          .map((e) => ChatMessageModel.fromJson(e))
          .toList();

      return MessagesResult.success(
        messages: messages,
        conversationTitle: data['conversation_title'] as String?,
      );
    }

    return MessagesResult.error(
      message: response.message ?? 'Erreur lors du chargement des messages',
    );
  }

  /// Envoie un message et reçoit la réponse de l'IA
  Future<SendMessageResult> sendMessage({
    required String message,
    int? conversationId,
  }) async {
    final response = await _apiService.post(
      ApiConstants.chatSend,
      body: {
        'message': message,
        if (conversationId != null) 'conversation_id': conversationId,
      },
    );

    if (response.success && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final aiMessage = ChatMessageModel.fromJson(data['message']);

      return SendMessageResult.success(
        message: aiMessage,
        conversationId: data['conversation_id'] as int,
        conversationTitle: data['conversation_title'] as String?,
      );
    }

    return SendMessageResult.error(
      message: response.message ?? 'Erreur lors de l\'envoi du message',
    );
  }

  /// Supprime une conversation
  Future<bool> deleteConversation(int conversationId) async {
    final response = await _apiService.delete(
      ApiConstants.chatDelete(conversationId),
    );
    return response.success;
  }
}

/// Résultat de la récupération des conversations
class ConversationsResult {
  final bool success;
  final List<ConversationModel>? conversations;
  final String? message;

  ConversationsResult({
    required this.success,
    this.conversations,
    this.message,
  });

  factory ConversationsResult.success({
    required List<ConversationModel> conversations,
  }) {
    return ConversationsResult(success: true, conversations: conversations);
  }

  factory ConversationsResult.error({required String message}) {
    return ConversationsResult(success: false, message: message);
  }
}

/// Résultat de la création d'une conversation
class CreateConversationResult {
  final bool success;
  final ConversationModel? conversation;
  final String? message;

  CreateConversationResult({
    required this.success,
    this.conversation,
    this.message,
  });

  factory CreateConversationResult.success({
    required ConversationModel conversation,
  }) {
    return CreateConversationResult(success: true, conversation: conversation);
  }

  factory CreateConversationResult.error({required String message}) {
    return CreateConversationResult(success: false, message: message);
  }
}

/// Résultat de la récupération des messages
class MessagesResult {
  final bool success;
  final List<ChatMessageModel>? messages;
  final String? conversationTitle;
  final String? message;

  MessagesResult({
    required this.success,
    this.messages,
    this.conversationTitle,
    this.message,
  });

  factory MessagesResult.success({
    required List<ChatMessageModel> messages,
    String? conversationTitle,
  }) {
    return MessagesResult(
      success: true,
      messages: messages,
      conversationTitle: conversationTitle,
    );
  }

  factory MessagesResult.error({required String message}) {
    return MessagesResult(success: false, message: message);
  }
}

/// Résultat de l'envoi d'un message
class SendMessageResult {
  final bool success;
  final ChatMessageModel? message;
  final int? conversationId;
  final String? conversationTitle;
  final String? errorMessage;

  SendMessageResult({
    required this.success,
    this.message,
    this.conversationId,
    this.conversationTitle,
    this.errorMessage,
  });

  factory SendMessageResult.success({
    required ChatMessageModel message,
    required int conversationId,
    String? conversationTitle,
  }) {
    return SendMessageResult(
      success: true,
      message: message,
      conversationId: conversationId,
      conversationTitle: conversationTitle,
    );
  }

  factory SendMessageResult.error({required String message}) {
    return SendMessageResult(success: false, errorMessage: message);
  }
}
