import 'package:hive/hive.dart';

part 'message_model.g.dart'; // Required for Hive type adapter generation

@HiveType(typeId: 0)
class MessageModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final String role; // 'user' or 'ai'

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final bool isError;

  @HiveField(5)
  final String? conversationId; // Group messages by conversation

  MessageModel({
    required this.id,
    required this.content,
    required this.role,
    required this.timestamp,
    this.isError = false,
    this.conversationId,
  });

  // Factory constructor for creating from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      content: json['content'] as String,
      role: json['role'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isError: json['isError'] as bool? ?? false,
      conversationId: json['conversationId'] as String?,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'role': role,
      'timestamp': timestamp.toIso8601String(),
      'isError': isError,
      'conversationId': conversationId,
    };
  }

  // Copy with method for immutability
  MessageModel copyWith({
    String? id,
    String? content,
    String? role,
    DateTime? timestamp,
    bool? isError,
    String? conversationId,
  }) {
    return MessageModel(
      id: id ?? this.id,
      content: content ?? this.content,
      role: role ?? this.role,
      timestamp: timestamp ?? this.timestamp,
      isError: isError ?? this.isError,
      conversationId: conversationId ?? this.conversationId,
    );
  }

  @override
  String toString() {
    return 'MessageModel(id: $id, role: $role, content: ${content.substring(0, content.length > 50 ? 50 : content.length)}..., timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MessageModel &&
        other.id == id &&
        other.content == content &&
        other.role == role &&
        other.timestamp == timestamp &&
        other.isError == isError &&
        other.conversationId == conversationId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    content.hashCode ^
    role.hashCode ^
    timestamp.hashCode ^
    isError.hashCode ^
    conversationId.hashCode;
  }
}