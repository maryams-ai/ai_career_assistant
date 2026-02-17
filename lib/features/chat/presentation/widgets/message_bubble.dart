import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../data/models/message_model.dart';
import '../../../../core/config/theme.dart';
import '../../../../core/constants/constants.dart';

class MessageBubbleEnhanced extends StatelessWidget {
  final MessageModel message;
  final String userName;

  const MessageBubbleEnhanced({
    Key? key,
    required this.message,
    required this.userName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AppConstants.userMessage;
    final isError = message.isError;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) _buildAvatar(context, isAI: true),
          if (!isUser) const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                _buildMessageContent(context, isUser, isError),
                const SizedBox(height: 6),
                _buildTimestamp(context, isUser),
              ],
            ),
          ),
          if (isUser) const SizedBox(width: 12),
          if (isUser) _buildAvatar(context, isAI: false),
        ],
      ),
    );
  }

  Widget _buildAvatar(BuildContext context, {required bool isAI}) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        gradient: isAI
            ? LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
        )
            : LinearGradient(
          colors: [AppTheme.accentColor, AppTheme.primaryColor],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: (isAI ? AppTheme.primaryColor : AppTheme.accentColor)
                .withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        isAI ? Icons.psychology_rounded : Icons.person_rounded,
        color: Colors.white,
        size: 22,
      ),
    );
  }

  Widget _buildMessageContent(
      BuildContext context, bool isUser, bool isError) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isError
            ? null
            : isUser
            ? LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : null,
        color: isError
            ? AppTheme.errorColor.withOpacity(0.1)
            : isUser
            ? null
            : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isUser ? 20 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 20),
        ),
        border: isUser || isError
            ? null
            : Border.all(
          color: Colors.grey.shade200,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isUser
                ? AppTheme.primaryColor.withOpacity(0.2)
                : Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isError)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: AppTheme.errorColor,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Error',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.errorColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          SelectableText(
            message.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: isError
                  ? AppTheme.errorColor
                  : isUser
                  ? Colors.white
                  : AppTheme.textPrimary,
              height: 1.6,
              fontSize: 15,
            ),
          ),
          if (!isUser && !isError) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildActionButton(
                  context,
                  icon: Icons.copy_rounded,
                  label: 'Copy',
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: message.content));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Copied to clipboard'),
                        duration: const Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton(
      BuildContext context, {
        required IconData icon,
        required String label,
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimestamp(BuildContext context, bool isUser) {
    final timeFormat = DateFormat('h:mm a');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          timeFormat.format(message.timestamp),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppTheme.textTertiary,
            fontSize: 11,
          ),
        ),
        if (isUser) ...[
          const SizedBox(width: 6),
          Icon(
            Icons.check_circle_rounded,
            size: 14,
            color: AppTheme.successColor,
          ),
        ],
      ],
    );
  }
}