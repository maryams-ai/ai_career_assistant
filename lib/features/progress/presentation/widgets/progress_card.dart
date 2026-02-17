import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../data/models/progress_model.dart';
import '../../../../core/config/theme.dart';

class ProgressCardFixed extends StatefulWidget {
  final ProgressModel progress;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Function(int)? onProgressChanged;

  const ProgressCardFixed({
    Key? key,
    required this.progress,
    this.onTap,
    this.onDelete,
    this.onProgressChanged,
  }) : super(key: key);

  @override
  State<ProgressCardFixed> createState() => _ProgressCardFixedState();
}

class _ProgressCardFixedState extends State<ProgressCardFixed> {
  late double _currentProgress;

  @override
  void initState() {
    super.initState();
    _currentProgress = widget.progress.progressPercentage.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            AppTheme.primaryColor.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildDescription(),
                const SizedBox(height: 20),
                _buildProgressSlider(),
                if (widget.progress.isCompleted) ...[
                  const SizedBox(height: 16),
                  _buildCompletedBadge(),
                ],
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildHeader() {
    return Row(
      children: [
        _buildCategoryIcon(),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.progress.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.progress.category,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Fixed: PopupMenu instead of direct IconButton
        PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert_rounded,
            color: AppTheme.textSecondary,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          onSelected: (value) {
            if (value == 'delete') {
              _showDeleteConfirmation();
            } else if (value == 'edit') {
              // TODO: Implement edit
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Edit feature coming soon!'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, color: AppTheme.primaryColor),
                  const SizedBox(width: 12),
                  const Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline_rounded, color: Colors.red),
                  SizedBox(width: 12),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Delete Progress?')),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${widget.progress.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Progress deleted'),
                  backgroundColor: AppTheme.errorColor,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryIcon() {
    IconData icon;
    Gradient gradient;

    switch (widget.progress.category) {
      case 'Skills Development':
        icon = Icons.psychology_rounded;
        gradient = LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
        );
        break;
      case 'Networking':
        icon = Icons.people_rounded;
        gradient = LinearGradient(
          colors: [AppTheme.accentColor, AppTheme.primaryColor],
        );
        break;
      case 'Job Applications':
        icon = Icons.work_rounded;
        gradient = LinearGradient(
          colors: [Colors.orange, Colors.deepOrange],
        );
        break;
      case 'Interview Prep':
        icon = Icons.speaker_notes_rounded;
        gradient = LinearGradient(
          colors: [Colors.purple, Colors.purpleAccent],
        );
        break;
      case 'Learning':
        icon = Icons.school_rounded;
        gradient = LinearGradient(
          colors: [Colors.green, Colors.lightGreen],
        );
        break;
      case 'Projects':
        icon = Icons.code_rounded;
        gradient = LinearGradient(
          colors: [Colors.blue, Colors.blueAccent],
        );
        break;
      default:
        icon = Icons.track_changes_rounded;
        gradient = LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
        );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }

  Widget _buildDescription() {
    return Text(
      widget.progress.description,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppTheme.textSecondary,
        height: 1.5,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildProgressSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: _currentProgress >= 100
                    ? LinearGradient(
                  colors: [AppTheme.successColor, Colors.green],
                )
                    : LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: (_currentProgress >= 100
                        ? AppTheme.successColor
                        : AppTheme.primaryColor)
                        .withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                '${_currentProgress.toInt()}%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 10,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 28),
            activeTrackColor: _currentProgress >= 100
                ? AppTheme.successColor
                : AppTheme.primaryColor,
            inactiveTrackColor: Colors.grey.shade200,
            thumbColor: Colors.white,
            overlayColor: (_currentProgress >= 100
                ? AppTheme.successColor
                : AppTheme.primaryColor)
                .withOpacity(0.2),
          ),
          child: Slider(
            value: _currentProgress,
            min: 0,
            max: 100,
            divisions: 20, // 5% increments
            label: '${_currentProgress.toInt()}%',
            onChanged: (value) {
              setState(() => _currentProgress = value);
            },
            onChangeEnd: (value) {
              widget.onProgressChanged?.call(value.toInt());
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedBadge() {
    final dateFormat = DateFormat('MMM d, y');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.successColor, Colors.green],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.successColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            'Completed on ${dateFormat.format(widget.progress.completedAt!)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}