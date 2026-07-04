import 'package:flutter/material.dart';

import '../../customization/todo_visibility.dart';
import '../../domain/entities/todo_entity.dart';
import '../theme/app_palette.dart';
import '../theme/todo_theme_data.dart';

/// Premium glass-style task card.
class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    this.onChat,
    this.visibility = const TodoVisibility(),
    this.theme,
  });

  final TodoEntity task;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback? onChat;
  final TodoVisibility visibility;
  final TodoThemeData? theme;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> with SingleTickerProviderStateMixin {
  late final AnimationController _checkController;
  late final Animation<double> _checkScale;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _checkScale = Tween<double>(begin: 1, end: 1.2).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.elasticOut),
    );
    if (widget.task.isCompleted) {
      _checkController.value = 1;
    }
  }

  @override
  void didUpdateWidget(TaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task.isCompleted != oldWidget.task.isCompleted) {
      if (widget.task.isCompleted) {
        _checkController.forward(from: 0);
      } else {
        _checkController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  Color get _primary => widget.theme?.primaryColor ?? AppPalette.primary;

  Color get _priorityColor => widget.task.priority != null
      ? AppPalette.priorityColor(widget.task.priority!)
      : _primary;

  @override
  Widget build(BuildContext context) {
    final radius = widget.theme?.cardRadius ?? 22.0;
    final completed = widget.task.isCompleted;

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppPalette.cardLight,
              AppPalette.surfaceElevated,
            ],
          ),
          border: Border.all(
            color: completed
                ? AppPalette.cardBorder.withValues(alpha: 0.5)
                : _priorityColor.withValues(alpha: 0.35),
          ),
          boxShadow: [
            BoxShadow(
              color: (completed ? Colors.black : _priorityColor)
                  .withValues(alpha: completed ? 0.2 : 0.16),
              blurRadius: _pressed ? 8 : 18,
              offset: Offset(0, _pressed ? 3 : 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScaleTransition(
                        scale: _checkScale,
                        child: _AnimatedCheckButton(
                          isCompleted: completed,
                          color: _priorityColor,
                          onTap: widget.onToggle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: _buildContent(context)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (widget.visibility.showPriority &&
                          widget.task.priority != null)
                        _PriorityChip(priority: widget.task.priority!),
                      if (widget.visibility.showAssignee &&
                          widget.task.isAssignedTask &&
                          widget.task.assignedToName != null) ...[
                        if (widget.visibility.showPriority &&
                            widget.task.priority != null)
                          const SizedBox(width: 8),
                        _MetaChip(
                          icon: Icons.person_rounded,
                          label: widget.task.assignedToName!,
                          color: AppPalette.accent,
                        ),
                      ],
                      const Spacer(),
                      if (widget.visibility.showTaskChat &&
                          widget.onChat != null)
                        _ActionPill(
                          icon: Icons.chat_bubble_rounded,
                          color: AppPalette.accent,
                          onPressed: widget.onChat!,
                        ),
                      if (widget.visibility.showEditTask)
                        _ActionPill(
                          icon: Icons.edit_rounded,
                          color: _primary,
                          onPressed: widget.onEdit,
                        ),
                      if (widget.visibility.showDeleteTask)
                        _ActionPill(
                          icon: Icons.delete_rounded,
                          color: const Color(0xFFFF5C7A),
                          onPressed: widget.onDelete,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: (widget.theme?.titleTextStyle ??
                  Theme.of(context).textTheme.titleMedium!)
              .copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            letterSpacing: -0.2,
            color: widget.task.isCompleted
                ? AppPalette.textMuted
                : AppPalette.textPrimary,
            decoration: widget.task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            decorationColor: AppPalette.textMuted,
          ),
          child: Text(widget.task.title),
        ),
        if (widget.task.description != null &&
            widget.task.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            widget.task.description!,
            style: widget.theme?.subtitleTextStyle ??
                const TextStyle(
                  color: AppPalette.textSecondary,
                  height: 1.4,
                  fontSize: 13,
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (widget.visibility.showDueDate && widget.task.dueDate != null) ...[
          const SizedBox(height: 8),
          _MetaChip(
            icon: Icons.schedule_rounded,
            label: _formatDate(widget.task.dueDate!),
            color: _primary,
          ),
        ],
      ],
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _AnimatedCheckButton extends StatelessWidget {
  const _AnimatedCheckButton({
    required this.isCompleted,
    required this.color,
    required this.onTap,
  });

  final bool isCompleted;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isCompleted
              ? LinearGradient(colors: [color, color.withValues(alpha: 0.7)])
              : null,
          color: isCompleted ? null : Colors.transparent,
          border: Border.all(
            color: isCompleted ? color : AppPalette.cardBorder,
            width: 2,
          ),
          boxShadow: isCompleted
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: isCompleted
              ? const Icon(
                  Icons.check_rounded,
                  key: ValueKey('checked'),
                  size: 18,
                  color: Colors.white,
                )
              : const SizedBox(key: ValueKey('unchecked')),
        ),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Material(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 16, color: color),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});

  final String priority;

  @override
  Widget build(BuildContext context) {
    final color = AppPalette.priorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}
