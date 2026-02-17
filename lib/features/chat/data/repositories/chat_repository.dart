import '../models/message_model.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/config/app_config.dart';

/// Repository for chat message operations
class ChatRepository {
  final StorageService _storage = StorageService.instance;

  /// Get all messages
  Future<List<MessageModel>> getAllMessages() async {
    try {
      final box = _storage.messagesBox;
      final messages = box.values
          .map((item) => MessageModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      // Sort by timestamp
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return messages;
    } catch (e) {
      print('Error getting messages: $e');
      return [];
    }
  }

  /// Get messages by conversation ID
  Future<List<MessageModel>> getMessagesByConversation(String conversationId) async {
    try {
      final allMessages = await getAllMessages();
      return allMessages
          .where((m) => m.conversationId == conversationId)
          .toList();
    } catch (e) {
      print('Error getting conversation messages: $e');
      return [];
    }
  }

  /// Save a message
  Future<void> saveMessage(MessageModel message) async {
    try {
      final box = _storage.messagesBox;
      await box.put(message.id, message.toJson());
    } catch (e) {
      print('Error saving message: $e');
      rethrow;
    }
  }

  /// Update a message
  Future<void> updateMessage(MessageModel message) async {
    try {
      final box = _storage.messagesBox;
      if (box.containsKey(message.id)) {
        await box.put(message.id, message.toJson());
      }
    } catch (e) {
      print('Error updating message: $e');
      rethrow;
    }
  }

  /// Delete a message
  Future<void> deleteMessage(String messageId) async {
    try {
      final box = _storage.messagesBox;
      await box.delete(messageId);
    } catch (e) {
      print('Error deleting message: $e');
      rethrow;
    }
  }

  /// Clear all messages
  Future<void> clearAllMessages() async {
    try {
      final box = _storage.messagesBox;
      await box.clear();
    } catch (e) {
      print('Error clearing messages: $e');
      rethrow;
    }
  }

  /// Get message count
  Future<int> getMessageCount() async {
    try {
      final box = _storage.messagesBox;
      return box.length;
    } catch (e) {
      print('Error getting message count: $e');
      return 0;
    }
  }

  /// Get recent messages (last N)
  Future<List<MessageModel>> getRecentMessages(int limit) async {
    try {
      final messages = await getAllMessages();
      return messages.reversed.take(limit).toList().reversed.toList();
    } catch (e) {
      print('Error getting recent messages: $e');
      return [];
    }
  }

  /// Search messages by content
  Future<List<MessageModel>> searchMessages(String query) async {
    try {
      final messages = await getAllMessages();
      return messages
          .where((m) => m.content.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      print('Error searching messages: $e');
      return [];
    }
  }

  /// Get all conversation IDs
  Future<List<String>> getAllConversationIds() async {
    try {
      final messages = await getAllMessages();
      final ids = messages
          .map((m) => m.conversationId)
          .where((id) => id != null)
          .cast<String>()
          .toSet()
          .toList();
      return ids;
    } catch (e) {
      print('Error getting conversation IDs: $e');
      return [];
    }
  }

  /// Delete conversation
  Future<void> deleteConversation(String conversationId) async {
    try {
      final messages = await getMessagesByConversation(conversationId);
      for (var message in messages) {
        await deleteMessage(message.id);
      }
    } catch (e) {
      print('Error deleting conversation: $e');
      rethrow;
    }
  }
}