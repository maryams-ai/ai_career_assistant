import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/reminder_model.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../../../core/services/notification_service.dart';

/// State class for reminders
class ReminderState {
  final List<ReminderModel> reminders;
  final bool isLoading;
  final String? error;

  ReminderState({
    this.reminders = const [],
    this.isLoading = false,
    this.error,
  });

  ReminderState copyWith({
    List<ReminderModel>? reminders,
    bool? isLoading,
    String? error,
  }) {
    return ReminderState(
      reminders: reminders ?? this.reminders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  // Computed properties
  List<ReminderModel> get activeReminders =>
      reminders.where((r) => r.isActive && !r.isPast).toList();

  List<ReminderModel> get inactiveReminders =>
      reminders.where((r) => !r.isActive).toList();

  List<ReminderModel> get upcomingReminders =>
      activeReminders
          .where((r) => r.scheduledTime.isAfter(DateTime.now()))
          .toList()
        ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
}

/// Reminder provider using StateNotifier
class ReminderNotifier extends StateNotifier<ReminderState> {
  final ReminderRepository _repository;
  final NotificationService _notificationService;

  ReminderNotifier(this._repository, this._notificationService)
      : super(ReminderState()) {
    _loadReminders();
  }

  /// Load all reminders
  Future<void> _loadReminders() async {
    state = state.copyWith(isLoading: true);
    try {
      final reminders = await _repository.getAllReminders();
      state = state.copyWith(
        reminders: reminders,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  /// Add new reminder
  Future<void> addReminder({
    required String title,
    required String description,
    required DateTime scheduledTime,
    required String frequency,
    String? category,
  }) async {
    // Generate unique notification ID
    final notificationId = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    final newReminder = ReminderModel(
      id: const Uuid().v4(),
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      frequency: frequency,
      createdAt: DateTime.now(),
      category: category,
      notificationId: notificationId,
    );

    try {
      // Save to database
      await _repository.saveReminder(newReminder);

      // Schedule notification
      await _scheduleNotification(newReminder);

      state = state.copyWith(
        reminders: [...state.reminders, newReminder],
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Schedule notification based on reminder
  Future<void> _scheduleNotification(ReminderModel reminder) async {
    if (!reminder.isActive || reminder.isPast) return;

    switch (reminder.frequency.toLowerCase()) {
      case 'once':
        await _notificationService.scheduleNotification(
          id: reminder.notificationId,
          title: reminder.title,
          body: reminder.description,
          scheduledTime: reminder.scheduledTime,
          payload: reminder.id,
        );
        break;

      case 'daily':
        await _notificationService.scheduleDailyNotification(
          id: reminder.notificationId,
          title: reminder.title,
          body: reminder.description,
          time: reminder.scheduledTime,
          payload: reminder.id,
        );
        break;

      case 'weekly':
      case 'monthly':
      // For weekly/monthly, schedule the next occurrence
        await _notificationService.scheduleNotification(
          id: reminder.notificationId,
          title: reminder.title,
          body: reminder.description,
          scheduledTime: reminder.scheduledTime,
          payload: reminder.id,
        );
        break;
    }
  }

  /// Update reminder
  Future<void> updateReminder(ReminderModel reminder) async {
    try {
      // Cancel old notification
      await _notificationService.cancelNotification(reminder.notificationId);

      // Save updated reminder
      await _repository.updateReminder(reminder);

      // Schedule new notification
      await _scheduleNotification(reminder);

      state = state.copyWith(
        reminders: state.reminders
            .map((r) => r.id == reminder.id ? reminder : r)
            .toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Toggle reminder active state
  Future<void> toggleReminder(String id) async {
    final reminder = state.reminders.firstWhere((r) => r.id == id);
    final updated = reminder.copyWith(isActive: !reminder.isActive);

    if (updated.isActive) {
      await _scheduleNotification(updated);
    } else {
      await _notificationService.cancelNotification(reminder.notificationId);
    }

    await updateReminder(updated);
  }

  /// Delete reminder
  Future<void> deleteReminder(String id) async {
    try {
      final reminder = state.reminders.firstWhere((r) => r.id == id);

      // Cancel notification
      await _notificationService.cancelNotification(reminder.notificationId);

      // Delete from database
      await _repository.deleteReminder(id);

      state = state.copyWith(
        reminders: state.reminders.where((r) => r.id != id).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Snooze reminder (delay by minutes)
  Future<void> snoozeReminder(String id, int minutes) async {
    final reminder = state.reminders.firstWhere((r) => r.id == id);
    final newTime = DateTime.now().add(Duration(minutes: minutes));

    final updated = reminder.copyWith(scheduledTime: newTime);
    await updateReminder(updated);
  }

  /// Get reminders for today
  List<ReminderModel> getTodayReminders() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    return state.activeReminders
        .where((r) =>
    r.scheduledTime.isAfter(today) &&
        r.scheduledTime.isBefore(tomorrow))
        .toList();
  }

  /// Get reminders by category
  List<ReminderModel> getRemindersByCategory(String category) {
    return state.reminders
        .where((r) => r.category == category)
        .toList();
  }

  /// Get statistics
  Map<String, int> getStatistics() {
    return {
      'total': state.reminders.length,
      'active': state.activeReminders.length,
      'inactive': state.inactiveReminders.length,
      'today': getTodayReminders().length,
    };
  }
}

/// Provider for reminder repository
final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepository();
});

/// Provider for notification service
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

/// Main reminder provider
final reminderProvider = StateNotifierProvider<ReminderNotifier, ReminderState>((ref) {
  final repository = ref.watch(reminderRepositoryProvider);
  final notificationService = ref.watch(notificationServiceProvider);
  return ReminderNotifier(repository, notificationService);
});