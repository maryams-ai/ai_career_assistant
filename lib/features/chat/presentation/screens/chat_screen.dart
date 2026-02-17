import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';

import '../../../../core/config/theme.dart';
import '../../../../core/services/local_user_service.dart';

class ChatScreenEnhanced extends ConsumerStatefulWidget {
  const ChatScreenEnhanced({Key? key}) : super(key: key);

  @override
  ConsumerState<ChatScreenEnhanced> createState() =>
      _ChatScreenEnhancedState();
}

class _ChatScreenEnhancedState
    extends ConsumerState<ChatScreenEnhanced> {
  final ScrollController _scrollController = ScrollController();
  String _userName = 'You';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final name = await LocalUserService.instance.getCurrentUserName();
    if (mounted && name != null) {
      setState(() => _userName = name);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final messages = chatState.messages;

    ref.listen(chatProvider, (_, __) => _scrollToBottom());

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor.withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: Column(
          children: [
            _buildAppBar(chatState, messages.length),
            Expanded(
              child: messages.isEmpty
                  ? _buildEmptyState()
                  : _buildMessages(messages),
            ),
            _buildInput(chatState),
          ],
        ),
      ),
    );
  }

  // ───────────────── APP BAR ─────────────────

  Widget _buildAppBar(chatState, int messageCount) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
        bottom: 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.secondaryColor,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.psychology_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Career Mentor',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                chatState.isLoading
                    ? const Text(
                  'Thinking...',
                  style: TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                )
                    : Text(
                  'Online • $messageCount messages',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.successColor,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'new') {
                ref.read(chatProvider.notifier).startNewConversation();
              }
              if (value == 'clear') {
                ref.read(chatProvider.notifier).clearAllMessages();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'new',
                child: Text('New conversation'),
              ),
              PopupMenuItem(
                value: 'clear',
                child: Text('Clear history'),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2);
  }

  // ───────────────── MESSAGES ─────────────────

  Widget _buildMessages(List messages) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];

        return MessageBubbleEnhanced(
          message: message,
          userName: _userName,
        )
            .animate()
            .fadeIn(duration: 250.ms)
            .slideX(
          begin: message.role == 'user' ? 0.1 : -0.1,
          end: 0,
        );
      },
    );
  }

  // ───────────────── EMPTY STATE ─────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline_rounded,
              size: 72,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(height: 24),
            const Text(
              'Start your career journey 🚀',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Ask about resumes, interviews,\nskills or career growth.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────── INPUT ─────────────────

  Widget _buildInput(chatState) {
    return SafeArea(
      child: ChatInputEnhanced(
        isLoading: chatState.isLoading,
        onSend: (text) {
          ref.read(chatProvider.notifier).sendMessage(text);
        },
      ),
    );
  }
}
