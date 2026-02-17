import 'package:hive/hive.dart';

part 'reminder_model.g.dart';

@HiveType(typeId: 2)
class ReminderModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final DateTime scheduledTime;

  @HiveField(4)
  final String frequency; // 'once', 'daily', 'weekly', 'monthly'

  @HiveField(5)
  final bool isActive;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final String? category;

  @HiveField(8)
  final int notificationId; // Unique ID for local notifications

  ReminderModel({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledTime,
    required this.frequency,
    this.isActive = true,
    required this.createdAt,
    this.category,
    required this.notificationId,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    return ReminderModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      scheduledTime: DateTime.parse(json['scheduledTime'] as String),
      frequency: json['frequency'] as String,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      category: json['category'] as String?,
      notificationId: json['notificationId'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'scheduledTime': scheduledTime.toIso8601String(),
      'frequency': frequency,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'category': category,
      'notificationId': notificationId,
    };
  }

  ReminderModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? scheduledTime,
    String? frequency,
    bool? isActive,
    DateTime? createdAt,
    String? category,
    int? notificationId,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      frequency: frequency ?? this.frequency,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      notificationId: notificationId ?? this.notificationId,
    );
  }

  bool get isPast => scheduledTime.isBefore(DateTime.now());

  @override
  String toString() {
    return 'ReminderModel(id: $id, title: $title, scheduledTime: $scheduledTime, frequency: $frequency, isActive: $isActive)';
  }
}