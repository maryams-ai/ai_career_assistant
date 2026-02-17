import '../models/progress_model.dart';
import '../../../../core/services/storage_service.dart';

/// Repository for progress operations
class ProgressRepository {
  final StorageService _storage = StorageService.instance;

  /// Get all progress items
  Future<List<ProgressModel>> getAllProgress() async {
    try {
      final box = _storage.progressBox;
      final items = box.values
          .map((item) => ProgressModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      // Sort by creation date (newest first)
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    } catch (e) {
      print('Error getting progress: $e');
      return [];
    }
  }

  /// Save progress item
  Future<void> saveProgress(ProgressModel progress) async {
    try {
      final box = _storage.progressBox;
      await box.put(progress.id, progress.toJson());
    } catch (e) {
      print('Error saving progress: $e');
      rethrow;
    }
  }

  /// Update progress item
  Future<void> updateProgress(ProgressModel progress) async {
    try {
      final box = _storage.progressBox;
      if (box.containsKey(progress.id)) {
        await box.put(progress.id, progress.toJson());
      }
    } catch (e) {
      print('Error updating progress: $e');
      rethrow;
    }
  }

  /// Delete progress item
  Future<void> deleteProgress(String progressId) async {
    try {
      final box = _storage.progressBox;
      await box.delete(progressId);
    } catch (e) {
      print('Error deleting progress: $e');
      rethrow;
    }
  }

  /// Get progress by ID
  Future<ProgressModel?> getProgressById(String id) async {
    try {
      final box = _storage.progressBox;
      final data = box.get(id);
      if (data != null) {
        return ProgressModel.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } catch (e) {
      print('Error getting progress by ID: $e');
      return null;
    }
  }

  /// Get progress by category
  Future<List<ProgressModel>> getProgressByCategory(String category) async {
    try {
      final allProgress = await getAllProgress();
      return allProgress.where((p) => p.category == category).toList();
    } catch (e) {
      print('Error getting progress by category: $e');
      return [];
    }
  }

  /// Get completed progress items
  Future<List<ProgressModel>> getCompletedProgress() async {
    try {
      final allProgress = await getAllProgress();
      return allProgress.where((p) => p.isCompleted).toList();
    } catch (e) {
      print('Error getting completed progress: $e');
      return [];
    }
  }

  /// Get active (not completed) progress items
  Future<List<ProgressModel>> getActiveProgress() async {
    try {
      final allProgress = await getAllProgress();
      return allProgress.where((p) => !p.isCompleted).toList();
    } catch (e) {
      print('Error getting active progress: $e');
      return [];
    }
  }

  /// Clear all progress items
  Future<void> clearAllProgress() async {
    try {
      final box = _storage.progressBox;
      await box.clear();
    } catch (e) {
      print('Error clearing progress: $e');
      rethrow;
    }
  }

  /// Get progress statistics
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final allProgress = await getAllProgress();
      final completed = allProgress.where((p) => p.isCompleted).length;
      final active = allProgress.length - completed;

      // Calculate average progress
      int totalProgress = 0;
      for (var item in allProgress) {
        totalProgress += item.progressPercentage;
      }
      final averageProgress = allProgress.isEmpty
          ? 0
          : totalProgress ~/ allProgress.length;

      // Progress by category
      final Map<String, int> byCategory = {};
      for (var item in allProgress) {
        byCategory[item.category] = (byCategory[item.category] ?? 0) + 1;
      }

      return {
        'total': allProgress.length,
        'completed': completed,
        'active': active,
        'averageProgress': averageProgress,
        'byCategory': byCategory,
      };
    } catch (e) {
      print('Error getting statistics: $e');
      return {};
    }
  }

  /// Search progress items
  Future<List<ProgressModel>> searchProgress(String query) async {
    try {
      final allProgress = await getAllProgress();
      return allProgress
          .where((p) =>
      p.title.toLowerCase().contains(query.toLowerCase()) ||
          p.description.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      print('Error searching progress: $e');
      return [];
    }
  }
}