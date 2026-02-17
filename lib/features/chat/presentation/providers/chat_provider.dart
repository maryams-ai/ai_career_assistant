import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/message_model.dart';
import '../../data/repositories/chat_repository.dart';
import '../../../../core/services/ai_service.dart';
import '../../../../core/services/local_user_service.dart';
import '../../../../core/constants/constants.dart';

/// State class for chat
class ChatState {
  final List<MessageModel> messages;
  final bool isLoading;
  final String? error;
  final String? currentConversationId;
  final String? userId;

  ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
    this.currentConversationId,
    this.userId,
  });

  ChatState copyWith({
    List<MessageModel>? messages,
    bool? isLoading,
    String? error,
    String? currentConversationId,
    String? userId,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentConversationId: currentConversationId ?? this.currentConversationId,
      userId: userId ?? this.userId,
    );
  }
}

/// Chat provider with user-specific filtering
class ChatNotifier extends StateNotifier<ChatState> {
  final ChatRepository _repository;
  final AIService _aiService;
  final LocalUserService _userService;

  ChatNotifier(this._repository, this._aiService, this._userService)
      : super(ChatState()) {
    _loadMessages();
  }

  /// Load messages for current user only
  Future<void> _loadMessages() async {
    try {
      // Get or create user
      final userId = await _userService.getOrCreateUser();

      // Load all messages
      final allMessages = await _repository.getAllMessages();

      // Filter by current user
      final userMessages = allMessages
          .where((m) => m.conversationId?.startsWith(userId) ?? false)
          .toList();

      state = state.copyWith(
        messages: userMessages,
        userId: userId,
        currentConversationId: userMessages.isNotEmpty
            ? userMessages.last.conversationId
            : '${userId}_${const Uuid().v4()}',
      );
    } catch (e) {
      print('Error loading messages: $e');
    }
  }

  /// Send a message to AI and get response
  Future<void> sendMessage(String content) async {
    if (content.trim().isEmpty) return;

    // Validate message length
    if (content.length > AppConstants.maxMessageLength) {
      state = state.copyWith(
        error:
        'Message too long. Maximum ${AppConstants.maxMessageLength} characters.',
      );
      return;
    }

    // Ensure user exists
    final userId = state.userId ?? await _userService.getOrCreateUser();
    final conversationId = state.currentConversationId ?? '${userId}_${const Uuid().v4()}';

    // Create user message
    final userMessage = MessageModel(
      id: const Uuid().v4(),
      content: content,
      role: AppConstants.userMessage,
      timestamp: DateTime.now(),
      conversationId: conversationId, // User-specific conversation ID
    );

    // Add user message to state
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isLoading: true,
      error: null,
      currentConversationId: conversationId,
      userId: userId,
    );

    // Save user message
    await _repository.saveMessage(userMessage);

    try {
      // Get conversation history for context
      final history = _getConversationHistory();

      // Get AI response
      final aiResponse = await _aiService.sendMessage(
        content,
        conversationHistory: history,
      );

      // Create AI message
      final aiMessage = MessageModel(
        id: const Uuid().v4(),
        content: aiResponse,
        role: AppConstants.aiMessage,
        timestamp: DateTime.now(),
        conversationId: conversationId,
      );

      // Add AI message to state
      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isLoading: false,
      );

      // Save AI message
      await _repository.saveMessage(aiMessage);
    } catch (e) {
      // Create error message
      final errorMessage = MessageModel(
        id: const Uuid().v4(),
        content: e.toString().replaceAll('Exception: ', ''),
        role: AppConstants.aiMessage,
        timestamp: DateTime.now(),
        isError: true,
        conversationId: conversationId,
      );

      state = state.copyWith(
        messages: [...state.messages, errorMessage],
        isLoading: false,
        error: e.toString(),
      );

      // Save error message
      await _repository.saveMessage(errorMessage);
    }
  }

  /// Get conversation history for AI context
  List<Map<String, String>> _getConversationHistory() {
    final recentMessages = state.messages
        .where((m) => m.conversationId == state.currentConversationId)
        .toList()
        .reversed
        .take(10)
        .toList()
        .reversed;

    return recentMessages.map((m) => {
      'role': m.role == AppConstants.userMessage ? 'user' : 'assistant',
      'content': m.content,
    }).toList();
  }

  /// Start a new conversation (keeps old messages)
  Future<void> startNewConversation() async {
    final userId = state.userId ?? await _userService.getOrCreateUser();
    state = state.copyWith(
      currentConversationId: '${userId}_${const Uuid().v4()}',
    );
  }

  /// Clear all messages for current user
  Future<void> clearAllMessages() async {
    // Delete user's messages from repository
    for (var message in state.messages) {
      await _repository.deleteMessage(message.id);
    }

    // Reset state
    final userId = state.userId ?? await _userService.getOrCreateUser();
    state = ChatState(
      currentConversationId: '${userId}_${const Uuid().v4()}',
      userId: userId,
    );
  }

  /// Delete a specific message
  Future<void> deleteMessage(String messageId) async {
    await _repository.deleteMessage(messageId);
    state = state.copyWith(
      messages: state.messages.where((m) => m.id != messageId).toList(),
    );
  }

  /// Get messages for current conversation
  List<MessageModel> getCurrentConversationMessages() {
    return state.messages
        .where((m) => m.conversationId == state.currentConversationId)
        .toList();
  }
}

/// Provider for local user service
final localUserServiceProvider = Provider<LocalUserService>((ref) {
  return LocalUserService.instance;
});

/// Provider for chat repository
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

/// Provider for AI service
final aiServiceProvider = Provider<AIService>((ref) {
  return AIService.instance;
});

/// Main chat provider with user filtering
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final repository = ref.watch(chatRepositoryProvider);
  final aiService = ref.watch(aiServiceProvider);
  final userService = ref.watch(localUserServiceProvider);
  return ChatNotifier(repository, aiService, userService);
});