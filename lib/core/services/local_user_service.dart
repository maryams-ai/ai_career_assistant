import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Simple local user management (no server needed)
class LocalUserService {
  static LocalUserService? _instance;
  static LocalUserService get instance {
    _instance ??= LocalUserService._internal();
    return _instance!;
  }

  LocalUserService._internal();

  static const String _keyCurrentUserId = 'current_user_id';
  static const String _keyCurrentUserName = 'current_user_name';
  static const String _keyHasUser = 'has_user';

  /// Check if user exists
  Future<bool> hasUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHasUser) ?? false;
  }

  /// Get current user ID
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrentUserId);
  }

  /// Get current user name
  Future<String?> getCurrentUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrentUserName);
  }

  /// Create or get user
  Future<String> getOrCreateUser({String? name}) async {
    final prefs = await SharedPreferences.getInstance();

    // Check if user already exists
    final existingUserId = prefs.getString(_keyCurrentUserId);
    if (existingUserId != null) {
      return existingUserId;
    }

    // Create new user
    final userId = const Uuid().v4();
    final userName = name ?? 'User ${DateTime.now().millisecondsSinceEpoch}';

    await prefs.setString(_keyCurrentUserId, userId);
    await prefs.setString(_keyCurrentUserName, userName);
    await prefs.setBool(_keyHasUser, true);

    return userId;
  }

  /// Update user name
  Future<void> updateUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentUserName, name);
  }

  /// Clear user (for testing)
  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCurrentUserId);
    await prefs.remove(_keyCurrentUserName);
    await prefs.setBool(_keyHasUser, false);
  }
}