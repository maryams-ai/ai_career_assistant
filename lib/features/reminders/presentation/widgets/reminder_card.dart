import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../data/models/reminder_model.dart';
import '../../../../core/config/theme.dart';

class ReminderCard extends StatelessWidget {
  final ReminderModel reminder;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;

  const ReminderCard({
    Key? key,
    required this.reminder,
    this.onTap,
    this.onToggle,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPast = reminder.isPast;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme, isPast),
              const SizedBox(height: 12),
              _buildDescription(theme),
              const SizedBox(height: 12),
              _buildTimeInfo(theme, isPast),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.2, end: 0);
  }

  Widget _buildHeader(ThemeData theme, bool isPast) {
    return Row(
      children: [
        _buildIcon(isPast),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            reminder.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              decoration: isPast ? TextDecoration.lineThrough : null,
              color: isPast ? AppTheme.textTertiary : AppTheme.textPrimary,
            ),
          ),
        ),
        if (onToggle != null)
          Switch(
            value: reminder.isActive,
            onChanged: (_) => onToggle?.call(),
            activeColor: AppTheme.primaryColor,
          ),
        if (onDelete != null)
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
            color: AppTheme.errorColor,
          ),
      ],
    );
  }

  Widget _buildIcon(bool isPast) {
    IconData icon;
    Color color;

    if (isPast) {
      icon = Icons.history;
      color = AppTheme.textTertiary;
    } else if (!reminder.isActive) {
      icon = Icons.notifications_off;
      color = Colors.orange;
    } else {
      icon = Icons.notifications_active;
      color = AppTheme.primaryColor;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildDescription(ThemeData theme) {
    return Text(
      reminder.description,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: reminder.isPast ? AppTheme.textTertiary : AppTheme.textSecondary,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildTimeInfo(ThemeData theme, bool isPast) {
    final dateFormat = DateFormat('MMM d, y • h:mm a');
    final now = DateTime.now();
    final difference = reminder.scheduledTime.difference(now);

    String timeText;
    Color timeColor;

    if (isPast) {
      timeText = 'Passed on ${dateFormat.format(reminder.scheduledTime)}';
      timeColor = AppTheme.textTertiary;
    } else if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        timeText = 'In ${difference.inMinutes} minutes';
        timeColor = AppTheme.errorColor;
      } else {
        timeText = 'Today at ${DateFormat('h:mm a').format(reminder.scheduledTime)}';
        timeColor = AppTheme.warningColor;
      }
    } else if (difference.inDays == 1) {
      timeText = 'Tomorrow at ${DateFormat('h:mm a').format(reminder.scheduledTime)}';
      timeColor = AppTheme.accentColor;
    } else {
      timeText = dateFormat.format(reminder.scheduledTime);
      timeColor = AppTheme.textSecondary;
    }

    return Row(
      children: [
        Icon(
          Icons.schedule,
          size: 16,
          color: timeColor,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            timeText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: timeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        _buildFrequencyBadge(theme),
      ],
    );
  }

  Widget _buildFrequencyBadge(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.secondaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        reminder.frequency,
        style: theme.textTheme.bodySmall?.copyWith(
          color: AppTheme.secondaryColor,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }
}