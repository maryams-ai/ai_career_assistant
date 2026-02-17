import '../models/reminder_model.dart';
import '../../../../core/services/storage_service.dart';

/// Repository for reminder operations
class ReminderRepository {
  final StorageService _storage = StorageService.instance;

  /// Get all reminders
  Future<List<ReminderModel>> getAllReminders() async {
    try {
      final box = _storage.remindersBox;
      final reminders = box.values
          .map((item) => ReminderModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      // Sort by scheduled time
      reminders.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
      return reminders;
    } catch (e) {
      print('Error getting reminders: $e');
      return [];
    }
  }

  /// Save reminder
  Future<void> saveReminder(ReminderModel reminder) async {
    try {
      final box = _storage.remindersBox;
      await box.put(reminder.id, reminder.toJson());
    } catch (e) {
      print('Error saving reminder: $e');
      rethrow;
    }
  }

  /// Update reminder
  Future<void> updateReminder(ReminderModel reminder) async {
    try {
      final box = _storage.remindersBox;
      if (box.containsKey(reminder.id)) {
        await box.put(reminder.id, reminder.toJson());
      }
    } catch (e) {
      print('Error updating reminder: $e');
      rethrow;
    }
  }

  /// Delete reminder
  Future<void> deleteReminder(String reminderId) async {
    try {
      final box = _storage.remindersBox;
      await box.delete(reminderId);
    } catch (e) {
      print('Error deleting reminder: $e');
      rethrow;
    }
  }

  /// Get reminder by ID
  Future<ReminderModel?> getReminderById(String id) async {
    try {
      final box = _storage.remindersBox;
      final data = box.get(id);
      if (data != null) {
        return ReminderModel.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } catch (e) {
      print('Error getting reminder by ID: $e');
      return null;
    }
  }

  /// Get active reminders
  Future<List<ReminderModel>> getActiveReminders() async {
    try {
      final allReminders = await getAllReminders();
      return allReminders
          .where((r) => r.isActive && !r.isPast)
          .toList();
    } catch (e) {
      print('Error getting active reminders: $e');
      return [];
    }
  }

  /// Get reminders for today
  Future<List<ReminderModel>> getTodayReminders() async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));

      final allReminders = await getAllReminders();
      return allReminders
          .where((r) =>
      r.isActive &&
          r.scheduledTime.isAfter(today) &&
          r.scheduledTime.isBefore(tomorrow))
          .toList();
    } catch (e) {
      print('Error getting today reminders: $e');
      return [];
    }
  }

  /// Get upcoming reminders (next 7 days)
  Future<List<ReminderModel>> getUpcomingReminders() async {
    try {
      final now = DateTime.now();
      final nextWeek = now.add(const Duration(days: 7));

      final allReminders = await getAllReminders();
      return allReminders
          .where((r) =>
      r.isActive &&
          r.scheduledTime.isAfter(now) &&
          r.scheduledTime.isBefore(nextWeek))
          .toList();
    } catch (e) {
      print('Error getting upcoming reminders: $e');
      return [];
    }
  }

  /// Get reminders by category
  Future<List<ReminderModel>> getRemindersByCategory(String category) async {
    try {
      final allReminders = await getAllReminders();
      return allReminders
          .where((r) => r.category == category)
          .toList();
    } catch (e) {
      print('Error getting reminders by category: $e');
      return [];
    }
  }

  /// Get reminders by frequency
  Future<List<ReminderModel>> getRemindersByFrequency(String frequency) async {
    try {
      final allReminders = await getAllReminders();
      return allReminders
          .where((r) => r.frequency.toLowerCase() == frequency.toLowerCase())
          .toList();
    } catch (e) {
      print('Error getting reminders by frequency: $e');
      return [];
    }
  }

  /// Clear all reminders
  Future<void> clearAllReminders() async {
    try {
      final box = _storage.remindersBox;
      await box.clear();
    } catch (e) {
      print('Error clearing reminders: $e');
      rethrow;
    }
  }

  /// Get reminder statistics
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final allReminders = await getAllReminders();
      final active = allReminders.where((r) => r.isActive).length;
      final today = await getTodayReminders();

      // Count by frequency
      final Map<String, int> byFrequency = {};
      for (var reminder in allReminders) {
        byFrequency[reminder.frequency] =
            (byFrequency[reminder.frequency] ?? 0) + 1;
      }

      return {
        'total': allReminders.length,
        'active': active,
        'inactive': allReminders.length - active,
        'today': today.length,
        'byFrequency': byFrequency,
      };
    } catch (e) {
      print('Error getting statistics: $e');
      return {};
    }
  }

  /// Search reminders
  Future<List<ReminderModel>> searchReminders(String query) async {
    try {
      final allReminders = await getAllReminders();
      return allReminders
          .where((r) =>
      r.title.toLowerCase().contains(query.toLowerCase()) ||
          r.description.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      print('Error searching reminders: $e');
      return [];
    }
  }
}