class AppConstants {
  // Route Names
  static const String onboardingRoute = '/onboarding';
  static const String homeRoute = '/home';
  static const String chatRoute = '/chat';
  static const String progressRoute = '/progress';
  static const String remindersRoute = '/reminders';
  static const String settingsRoute = '/settings';

  // Storage Keys
  static const String userNameKey = 'user_name';
  static const String userCareerKey = 'user_career';
  static const String userGoalsKey = 'user_goals';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String themeKey = 'theme_mode';

  // Message Types
  static const String userMessage = 'user';
  static const String aiMessage = 'ai';
  static const String systemMessage = 'system';

  // Progress Categories
  static const List<String> progressCategories = [
    'Skills Development',
    'Networking',
    'Job Applications',
    'Interview Prep',
    'Learning',
    'Projects',
  ];

  // Goal Types
  static const List<String> goalTypes = [
    'Short-term (1-3 months)',
    'Medium-term (3-6 months)',
    'Long-term (6+ months)',
  ];

  // Reminder Frequencies
  static const List<String> reminderFrequencies = [
    'Daily',
    'Weekly',
    'Monthly',
    'Custom',
  ];

  // Error Messages
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError = 'No internet connection. Please check your network.';
  static const String apiError = 'Failed to get response from AI. Please try again.';
  static const String storageError = 'Failed to save data. Please try again.';

  // Success Messages
  static const String messageSentSuccess = 'Message sent successfully';
  static const String progressSavedSuccess = 'Progress saved successfully';
  static const String reminderSetSuccess = 'Reminder set successfully';

  // Validation
  static const int minMessageLength = 1;
  static const int maxMessageLength = 1000;
  static const int minGoalLength = 3;
  static const int maxGoalLength = 200;
}