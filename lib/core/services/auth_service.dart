import 'package:shared_preferences/shared_preferences.dart';

/// Simple local authentication (no Firebase needed)
class AuthService {
  static AuthService? _instance;
  static AuthService get instance {
    _instance ??= AuthService._internal();
    return _instance!;
  }

  AuthService._internal();

  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserId = 'user_id';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Get current user ID
  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  // Get current user email
  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  // Get current user name
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  // Sign up (simple - just saves locally)
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    // Validate
    if (!isValidEmail(email)) {
      throw Exception('Invalid email address');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    final prefs = await SharedPreferences.getInstance();

    // Generate simple user ID
    final userId = DateTime.now().millisecondsSinceEpoch.toString();

    // Save user data
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserName, name);

    // In a real app, you'd save password hash, but for local testing:
    await prefs.setString('password_$email', password);
  }

  // Sign in (simple - checks local storage)
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Check if user exists
    final savedPassword = prefs.getString('password_$email');

    if (savedPassword == null) {
      throw Exception('No account found with this email');
    }

    if (savedPassword != password) {
      throw Exception('Incorrect password');
    }

    // Get user data
    final userId = DateTime.now().millisecondsSinceEpoch.toString();
    final userName = email.split('@')[0]; // Simple name from email

    // Mark as logged in
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserName, userName);
  }

  // Sign out
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserName);
  }

  // Update profile
  Future<void> updateProfile({String? name}) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null) {
      await prefs.setString(_keyUserName, name);
    }
  }

  // Validate email
  bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}