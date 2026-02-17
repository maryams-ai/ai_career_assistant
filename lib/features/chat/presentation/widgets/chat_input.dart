import 'package:flutter/material.dart';
import '../../../../core/config/theme.dart';
import '../../../../core/constants/constants.dart';

class ChatInputEnhanced extends StatefulWidget {
  final Function(String) onSend;
  final bool isLoading;

  const ChatInputEnhanced({
    Key? key,
    required this.onSend,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<ChatInputEnhanced> createState() => _ChatInputEnhancedState();
}

class _ChatInputEnhancedState extends State<ChatInputEnhanced> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _hasText = _controller.text.trim().isNotEmpty;
    });
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isLoading) return;

    if (text.length > AppConstants.maxMessageLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Message too long. Maximum ${AppConstants.maxMessageLength} characters.',
          ),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    widget.onSend(text);
    _controller.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _focusNode.hasFocus
                      ? AppTheme.primaryColor
                      : Colors.grey.shade300,
                  width: _focusNode.hasFocus ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      enabled: !widget.isLoading,
                      maxLines: null,
                      maxLength: AppConstants.maxMessageLength,
                      textCapitalization: TextCapitalization.sentences,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        hintText: widget.isLoading
                            ? 'AI is thinking...'
                            : 'Ask me anything...',
                        hintStyle: TextStyle(
                          color: AppTheme.textTertiary,
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        counterText: '', // Hide character counter
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                      onSubmitted: (_) => _handleSend(),
                    ),
                  ),
                  if (_hasText && !widget.isLoading)
                    IconButton(
                      icon: Icon(
                        Icons.attach_file_rounded,
                        color: AppTheme.textSecondary,
                        size: 22,
                      ),
                      onPressed: () {
                        // TODO: Implement file attachment
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                            const Text('File attachment coming soon!'),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          _buildSendButton(),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    final canSend = _hasText && !widget.isLoading;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: canSend ? AppTheme.primaryColor : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(28),
        elevation: canSend ? 4 : 0,
        shadowColor: AppTheme.primaryColor.withOpacity(0.4),
        child: InkWell(
          onTap: canSend ? _handleSend : null,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: canSend
                  ? LinearGradient(
                colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
                  : null,
            ),
            child: widget.isLoading
                ? Padding(
              padding: const EdgeInsets.all(16),
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white,
                ),
              ),
            )
                : Icon(
              Icons.send_rounded,
              color: canSend ? Colors.white : Colors.grey.shade500,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}