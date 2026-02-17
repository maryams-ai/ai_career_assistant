import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/chat/data/models/message_model.dart';
import '../../features/progress/data/models/progress_model.dart';
import '../../features/reminders/data/models/reminder_model.dart';
import '../config/app_config.dart';

/// Service for managing local storage using Hive
class StorageService {
  static StorageService? _instance;
  static StorageService get instance {
    _instance ??= StorageService._internal();
    return _instance!;
  }

  StorageService._internal();

  // Box references
  Box? _messagesBox;
  Box? _progressBox;
  Box? _remindersBox;
  Box? _settingsBox;

  // Getters for boxes
  Box get messagesBox {
    if (_messagesBox == null || !_messagesBox!.isOpen) {
      throw Exception('Messages box is not initialized. Call init() first.');
    }
    return _messagesBox!;
  }

  Box get progressBox {
    if (_progressBox == null || !_progressBox!.isOpen) {
      throw Exception('Progress box is not initialized. Call init() first.');
    }
    return _progressBox!;
  }

  Box get remindersBox {
    if (_remindersBox == null || !_remindersBox!.isOpen) {
      throw Exception('Reminders box is not initialized. Call init() first.');
    }
    return _remindersBox!;
  }

  Box get settingsBox {
    if (_settingsBox == null || !_settingsBox!.isOpen) {
      throw Exception('Settings box is not initialized. Call init() first.');
    }
    return _settingsBox!;
  }

  /// Initialize Hive and open all boxes
  Future<void> init() async {
    try {
      // Initialize Hive
      await Hive.initFlutter();

      // Register adapters (will be generated)
      // Note: Run 'flutter packages pub run build_runner build' to generate adapters
      Hive.registerAdapter(MessageModelAdapter());
      Hive.registerAdapter(ProgressModelAdapter());
      Hive.registerAdapter(ReminderModelAdapter());

      // Open boxes
      _messagesBox = await Hive.openBox(AppConfig.messagesBox);
      _progressBox = await Hive.openBox(AppConfig.progressBox);
      _remindersBox = await Hive.openBox(AppConfig.remindersBox);
      _settingsBox = await Hive.openBox(AppConfig.settingsBox);

      print('✅ Storage Service initialized successfully');
    } catch (e) {
      print('❌ Error initializing Storage Service: $e');
      rethrow;
    }
  }

  /// Save a value to a specific box
  Future<void> save(String boxName, String key, dynamic value) async {
    try {
      final box = await Hive.openBox(boxName);
      await box.put(key, value);
    } catch (e) {
      print('Error saving to $boxName: $e');
      rethrow;
    }
  }

  /// Get a value from a specific box
  dynamic get(String boxName, String key, {dynamic defaultValue}) {
    try {
      final box = Hive.box(boxName);
      return box.get(key, defaultValue: defaultValue);
    } catch (e) {
      print('Error getting from $boxName: $e');
      return defaultValue;
    }
  }

  /// Delete a value from a specific box
  Future<void> delete(String boxName, String key) async {
    try {
      final box = Hive.box(boxName);
      await box.delete(key);
    } catch (e) {
      print('Error deleting from $boxName: $e');
      rethrow;
    }
  }

  /// Clear all data from a specific box
  Future<void> clearBox(String boxName) async {
    try {
      final box = Hive.box(boxName);
      await box.clear();
    } catch (e) {
      print('Error clearing $boxName: $e');
      rethrow;
    }
  }

  /// Get all values from a specific box
  List<dynamic> getAllValues(String boxName) {
    try {
      final box = Hive.box(boxName);
      return box.values.toList();
    } catch (e) {
      print('Error getting all values from $boxName: $e');
      return [];
    }
  }

  /// Check if a key exists in a box
  bool exists(String boxName, String key) {
    try {
      final box = Hive.box(boxName);
      return box.containsKey(key);
    } catch (e) {
      print('Error checking existence in $boxName: $e');
      return false;
    }
  }

  /// Close all boxes and cleanup
  Future<void> dispose() async {
    try {
      await _messagesBox?.close();
      await _progressBox?.close();
      await _remindersBox?.close();
      await _settingsBox?.close();
      print('✅ Storage Service disposed');
    } catch (e) {
      print('❌ Error disposing Storage Service: $e');
    }
  }

  /// Get storage statistics
  Map<String, int> getStats() {
    return {
      'messages': _messagesBox?.length ?? 0,
      'progress': _progressBox?.length ?? 0,
      'reminders': _remindersBox?.length ?? 0,
      'settings': _settingsBox?.length ?? 0,
    };
  }
}