import 'package:flutter/material.dart';

import '../../customization/todo_visibility.dart';
import '../../domain/entities/todo_entity.dart';
import '../theme/app_palette.dart';
import '../theme/todo_theme_data.dart';

/// Animated task card with priority accent and completion transitions.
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
    _checkScale = Tween<double>(begin: 1, end: 1.25).animate(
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

  Color get _primary =>
      widget.theme?.primaryColor ?? AppPalette.primary;

  Color get _priorityColor => widget.task.priority != null
      ? AppPalette.priorityColor(widget.task.priority!)
      : _primary;

  @override
  Widget build(BuildContext context) {
    final radius = widget.theme?.cardRadius ?? 16.0;

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: _priorityColor.withValues(alpha: 0.12),
              blurRadius: _pressed ? 6 : 14,
              offset: Offset(0, _pressed ? 2 : 6),
            ),
          ],
        ),
        child: Material(
          color: AppPalette.cardLight,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    width: 5,
                    color: widget.task.isCompleted
                        ? Colors.grey.shade300
                        : _priorityColor,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 8, 14),
                      child: Row(
                        children: [
                          ScaleTransition(
                            scale: _checkScale,
                            child: _AnimatedCheckButton(
                              isCompleted: widget.task.isCompleted,
                              color: _primary,
                              onTap: widget.onToggle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _buildContent(context)),
                          _buildActions(),
                        ],
                      ),
                    ),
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
            fontWeight: FontWeight.w600,
            color: widget.task.isCompleted
                ? AppPalette.textSecondary
                : AppPalette.textPrimary,
            decoration: widget.task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            decorationColor: AppPalette.textSecondary,
          ),
          child: Text(widget.task.title),
        ),
        if (widget.task.description != null &&
            widget.task.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            widget.task.description!,
            style: widget.theme?.subtitleTextStyle ??
                Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppPalette.textSecondary,
                      height: 1.4,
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
        if (widget.visibility.showPriority && widget.task.priority != null) ...[
          const SizedBox(height: 8),
          _PriorityChip(priority: widget.task.priority!),
        ],
        if (widget.visibility.showAssignee &&
            widget.task.isAssignedTask &&
            widget.task.assignedToName != null) ...[
          const SizedBox(height: 8),
          _MetaChip(
            icon: Icons.assignment_ind_outlined,
            label: widget.task.assignedToName!,
            color: AppPalette.accent,
          ),
        ],
      ],
    );
  }

  Widget _buildActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.visibility.showTaskChat && widget.onChat != null)
          _ActionIcon(
            icon: Icons.chat_bubble_outline_rounded,
            color: AppPalette.accent,
            onPressed: widget.onChat!,
          ),
        if (widget.visibility.showEditTask)
          _ActionIcon(
            icon: Icons.edit_rounded,
            color: _primary,
            onPressed: widget.onEdit,
          ),
        if (widget.visibility.showDeleteTask)
          _ActionIcon(
            icon: Icons.delete_outline_rounded,
            color: const Color(0xFFEF4444),
            onPressed: widget.onDelete,
          ),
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
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isCompleted ? color : Colors.transparent,
          border: Border.all(
            color: isCompleted ? color : Colors.grey.shade400,
            width: 2,
          ),
          boxShadow: isCompleted
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation,
            child: child,
          ),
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

class _ActionIcon extends StatefulWidget {
  const _ActionIcon({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  State<_ActionIcon> createState() => _ActionIconState();
}

class _ActionIconState extends State<_ActionIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.1 : 1,
        duration: const Duration(milliseconds: 150),
        child: IconButton(
          visualDensity: VisualDensity.compact,
          icon: Icon(widget.icon, size: 20, color: widget.color),
          onPressed: widget.onPressed,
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
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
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
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: color,
        ),
      ),
    );
  }
}
