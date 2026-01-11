import 'package:flutter/foundation.dart';
import '../../data/models/chat_model.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/services/api_service.dart';

/// Provider pour le chatbot IA
class ChatProvider extends ChangeNotifier {
  final ChatRepository _chatRepository;

  List<ConversationModel> _conversations = [];
  List<ChatMessageModel> _messages = [];
  int? _currentConversationId;
  String? _currentConversationTitle;
  bool _isLoading = false;
  bool _isSending = false;
  String? _error;

  ChatProvider(ApiService apiService)
      : _chatRepository = ChatRepository(apiService);

  // Getters
  List<ConversationModel> get conversations => _conversations;
  List<ChatMessageModel> get messages => _messages;
  int? get currentConversationId => _currentConversationId;
  String? get currentConversationTitle => _currentConversationTitle;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get error => _error;

  /// Charge la liste des conversations
  Future<void> loadConversations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _chatRepository.getConversations();

    _isLoading = false;

    if (result.success) {
      _conversations = result.conversations ?? [];
    } else {
      _error = result.message;
    }

    notifyListeners();
  }

  /// Ouvre une conversation existante
  Future<void> openConversation(int conversationId) async {
    _isLoading = true;
    _currentConversationId = conversationId;
    _messages = [];
    _error = null;
    notifyListeners();

    final result = await _chatRepository.getMessages(conversationId);

    _isLoading = false;

    if (result.success) {
      _messages = result.messages ?? [];
      _currentConversationTitle = result.conversationTitle;
    } else {
      _error = result.message;
    }

    notifyListeners();
  }

  /// Démarre une nouvelle conversation
  void startNewConversation() {
    _currentConversationId = null;
    _currentConversationTitle = 'Nouvelle conversation';
    _messages = [];
    _error = null;
    notifyListeners();
  }

  /// Envoie un message
  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    _isSending = true;
    _error = null;

    // Ajouter le message utilisateur localement
    final userMessage = ChatMessageModel.userMessage(content);
    _messages.add(userMessage);

    // Ajouter un message de chargement
    _messages.add(ChatMessageModel.loading());
    notifyListeners();

    final result = await _chatRepository.sendMessage(
      message: content,
      conversationId: _currentConversationId,
    );

    // Retirer le message de chargement
    _messages.removeWhere((m) => m.isLoading);

    _isSending = false;

    if (result.success) {
      // Ajouter la réponse de l'IA
      if (result.message != null) {
        _messages.add(result.message!);
      }

      // Mettre à jour l'ID de conversation si nouvelle
      if (_currentConversationId == null && result.conversationId != null) {
        _currentConversationId = result.conversationId;
        _currentConversationTitle = result.conversationTitle;

        // Rafraîchir la liste des conversations
        loadConversations();
      }
    } else {
      _error = result.errorMessage;
    }

    notifyListeners();
  }

  /// Supprime une conversation
  Future<bool> deleteConversation(int conversationId) async {
    final success = await _chatRepository.deleteConversation(conversationId);

    if (success) {
      _conversations.removeWhere((c) => c.id == conversationId);

      if (_currentConversationId == conversationId) {
        _currentConversationId = null;
        _messages = [];
      }

      notifyListeners();
    }

    return success;
  }

  /// Efface l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
