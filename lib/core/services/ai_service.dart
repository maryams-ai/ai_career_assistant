import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

/// Service for handling AI interactions with Groq API (FREE & FAST)
class AIService {
  static AIService? _instance;
  static AIService get instance {
    _instance ??= AIService._internal();
    return _instance!;
  }

  AIService._internal();

  final String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  Future<String> sendMessage(
      String message, {
        List<Map<String, String>>? conversationHistory,
      }) async {
    try {
      // Validate API key
      if (AppConfig.groqApiKey == 'YOUR_GROQ_API_KEY_HERE' ||
          AppConfig.groqApiKey.isEmpty) {
        throw Exception(
            'Please set your Groq API key in lib/core/config/app_config.dart\n'
                'Get it FREE at: https://console.groq.com/keys'
        );
      }

      print('🔍 Sending request to Groq API...');

      // Build messages array
      final messages = <Map<String, String>>[
        {'role': 'system', 'content': AppConfig.systemPrompt},
      ];

      // Add conversation history
      if (conversationHistory != null && conversationHistory.isNotEmpty) {
        messages.addAll(conversationHistory.take(10));
      }

      // Add current message
      messages.add({'role': 'user', 'content': message});

      // Send request
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConfig.groqApiKey}',
        },
        body: jsonEncode({
          'model': AppConfig.aiModel, // 'llama3-70b-8192'
          'messages': messages,
          'max_tokens': AppConfig.maxTokens,
          'temperature': AppConfig.temperature,
        }),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout. Please try again.');
        },
      );

      print('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final aiResponse = data['choices'][0]['message']['content'] as String;
        print('✅ Response received successfully');
        return aiResponse.trim();

      } else if (response.statusCode == 401) {
        print('❌ 401 Error: Invalid API key');
        throw Exception('Invalid API key. Please check your Groq API key.');

      } else if (response.statusCode == 404) {
        print('❌ 404 Error: Endpoint not found');
        print('Response: ${response.body}');
        throw Exception('API endpoint not found. Please check your configuration.');

      } else if (response.statusCode == 429) {
        print('❌ 429 Error: Rate limit');
        throw Exception('Rate limit exceeded. Please try again in a minute.');

      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']['message'] ?? 'Unknown error';
        print('❌ Error: $errorMessage');
        throw Exception('API Error: $errorMessage');
      }
    } catch (e) {
      print('❌ AI Service Error: $e');

      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw Exception('No internet connection. Please check your network.');
      } else if (e.toString().contains('timeout')) {
        throw Exception('Request timeout. Please try again.');
      } else {
        rethrow;
      }
    }
  }

  bool isConfigured() {
    return AppConfig.groqApiKey != 'YOUR_GROQ_API_KEY_HERE' &&
        AppConfig.groqApiKey.isNotEmpty &&
        AppConfig.groqApiKey.startsWith('gsk_');
  }

  Future<String> generateCareerSuggestion({
    required String careerField,
    required String currentLevel,
    String? goals,
  }) async {
    final prompt = '''
Based on the following information, provide 3 specific, actionable career development suggestions:

Career Field: $careerField
Current Level: $currentLevel
${goals != null ? 'Goals: $goals' : ''}

Format: Return only a numbered list of 3 suggestions, each 1-2 sentences.
''';

    return await sendMessage(prompt);
  }

  Future<String> analyzeProgress({
    required List<String> completedTasks,
    required List<String> pendingTasks,
  }) async {
    final prompt = '''
Analyze this career progress and provide encouraging feedback and next steps:

Completed:
${completedTasks.map((t) => '- $t').join('\n')}

Pending:
${pendingTasks.map((t) => '- $t').join('\n')}

Provide: 1) Brief celebration of progress, 2) One specific next action.
Keep response under 100 words.
''';

    return await sendMessage(prompt);
  }
}