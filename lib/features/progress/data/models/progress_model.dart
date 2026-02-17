import 'package:hive/hive.dart';

part 'progress_model.g.dart';

@HiveType(typeId: 1)
class ProgressModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime? completedAt;

  @HiveField(6)
  final bool isCompleted;

  @HiveField(7)
  final int progressPercentage; // 0-100

  @HiveField(8)
  final String? notes;

  @HiveField(9)
  final List<String>? milestones;

  ProgressModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    this.completedAt,
    this.isCompleted = false,
    this.progressPercentage = 0,
    this.notes,
    this.milestones,
  });

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      isCompleted: json['isCompleted'] as bool? ?? false,
      progressPercentage: json['progressPercentage'] as int? ?? 0,
      notes: json['notes'] as String?,
      milestones: (json['milestones'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'isCompleted': isCompleted,
      'progressPercentage': progressPercentage,
      'notes': notes,
      'milestones': milestones,
    };
  }

  ProgressModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? createdAt,
    DateTime? completedAt,
    bool? isCompleted,
    int? progressPercentage,
    String? notes,
    List<String>? milestones,
  }) {
    return ProgressModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      isCompleted: isCompleted ?? this.isCompleted,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      notes: notes ?? this.notes,
      milestones: milestones ?? this.milestones,
    );
  }

  @override
  String toString() {
    return 'ProgressModel(id: $id, title: $title, category: $category, progress: $progressPercentage%, completed: $isCompleted)';
  }
}