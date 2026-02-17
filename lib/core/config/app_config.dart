class AppConfig {
  static const String groqApiKey = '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'; // ← Your Groq key
  //static const String aiModel = 'llama-3.1-70b-versatile'; // ⭐ BEST - Most capable
   static const String aiModel = 'llama-3.1-8b-instant'; // Faster, still good
  // static const String aiModel = 'mixtral-8x7b-32768'; // Alternative
  static const int maxTokens = 500;
  static const double temperature = 0.7;

  // App Settings
  static const String appName = 'AI Career Mentor';
  static const String appVersion = '1.0.0';

  // Database
  static const String dbName = 'career_mentor.db';
  static const int dbVersion = 1;

  // Hive Boxes
  static const String messagesBox = 'messages';
  static const String progressBox = 'progress';
  static const String remindersBox = 'reminders';
  static const String settingsBox = 'settings';

  // Notification Channels
  static const String reminderChannelId = 'reminders';
  static const String reminderChannelName = 'Career Reminders';
  static const String reminderChannelDescription = 'Notifications for career goals and tasks';

  // System Prompt for AI
  static const String systemPrompt = '''
You are an expert AI Career Mentor and Personal Assistant. Your role is to:

1. Provide personalized career guidance and advice
2. Help users set and track career goals
3. Offer actionable steps for professional development
4. Motivate and encourage users in their career journey
5. Answer questions about resume building, interviews, skills development, and career transitions
6. Be empathetic, supportive, and professional

Always:
- Keep responses concise but helpful (2-4 paragraphs)
- Use a warm, encouraging tone
- Provide specific, actionable advice
- Ask clarifying questions when needed
- Remember context from previous messages
- Celebrate user progress and achievements

Format your responses clearly with proper paragraphs.
''';

  // Feature Flags
  static const bool enableOfflineMode = true;
  static const bool enableNotifications = true;
  static const bool enableAnalytics = false;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 16.0;
  static const double buttonBorderRadius = 12.0;

  // Timing
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration typingDelay = Duration(milliseconds: 50);

  // Limits
  static const int maxMessageLength = 1000;
  static const int maxMessagesPerDay = 100;
  static const int conversationHistoryLimit = 20;
}