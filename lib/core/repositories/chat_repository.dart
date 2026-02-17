import 'package:hive/hive.dart';
import '../../features/chat/data/models/message_model.dart';
import '../config/app_config.dart';
import '../services/storage_service.dart';


class ChatRepository {
  final Box<MessageModel> _messagesBox = Hive.box<MessageModel>(AppConfig.messagesBox);

  /// Add a message to Hive
  Future<void> addMessage(MessageModel message) async {
    await _messagesBox.put(message.id, message);
  }

  /// Get all messages (optionally by conversationId)
  List<MessageModel> getAllMessages({String? conversationId}) {
    final messages = _messagesBox.values.toList();
    if (conversationId != null) {
      return messages.where((m) => m.conversationId == conversationId).toList();
    }
    return messages;
  }

  /// Delete a message by ID
  Future<void> deleteMessage(String id) async {
    await _messagesBox.delete(id);
  }

  /// Clear all messages
  Future<void> clearAllMessages() async {
    await _messagesBox.clear();
  }
}
