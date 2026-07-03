import 'package:flutter/material.dart';

import '../../core/config/todo_config.dart';
import '../../core/constants/app_constants.dart';
import '../../customization/todo_visibility.dart';
import '../../domain/entities/assignee_entity.dart';
import '../../domain/entities/task_type.dart';
import '../../domain/entities/todo_entity.dart';
import '../theme/app_palette.dart';
import '../theme/todo_theme_data.dart';

/// Animated bottom sheet for creating or editing a task.
class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({
    super.key,
    this.existingTask,
    this.visibility = const TodoVisibility(),
    this.theme,
    this.assignees = const [],
    this.currentUser,
    required this.onSubmit,
  });

  final TodoEntity? existingTask;
  final TodoVisibility visibility;
  final TodoThemeData? theme;
  final List<Assignee> assignees;
  final TodoUser? currentUser;
  final void Function(TodoEntity task) onSubmit;

  static Future<void> show(
    BuildContext context, {
    TodoEntity? existingTask,
    TodoVisibility visibility = const TodoVisibility(),
    TodoThemeData? theme,
    List<Assignee> assignees = const [],
    TodoUser? currentUser,
    required void Function(TodoEntity task) onSubmit,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: AddTaskSheet(
          existingTask: existingTask,
          visibility: visibility,
          theme: theme,
          assignees: assignees,
          currentUser: currentUser,
          onSubmit: onSubmit,
        ),
      ),
    );
  }

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final AnimationController _entryController;
  late final Animation<Offset> _slide;
  DateTime? _dueDate;
  String? _priority;
  TaskType _taskType = TaskType.self;
  Assignee? _selectedAssignee;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.existingTask != null;
    _titleController = TextEditingController(
      text: widget.existingTask?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existingTask?.description ?? '',
    );
    _dueDate = widget.existingTask?.dueDate;
    _priority = widget.existingTask?.priority;
    _taskType = widget.existingTask?.taskType ?? TaskType.self;
    if (widget.existingTask?.assignedTo != null) {
      for (final assignee in widget.assignees) {
        if (assignee.id == widget.existingTask!.assignedTo) {
          _selectedAssignee = assignee;
          break;
        }
      }
      _selectedAssignee ??= Assignee(
        id: widget.existingTask!.assignedTo!,
        name: widget.existingTask!.assignedToName ?? 'Unknown',
      );
    }

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    ));
    _entryController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, size: 20) : null,
      filled: true,
      fillColor: AppPalette.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: widget.theme?.primaryColor ?? AppPalette.primary,
          width: 1.5,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary =
        widget.theme?.primaryColor ?? AppPalette.primary;

    return SlideTransition(
      position: _slide,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Color(0x1A6366F1),
              blurRadius: 24,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppPalette.headerGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _isEditing ? Icons.edit_rounded : Icons.add_task_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    _isEditing ? 'Edit Task' : 'New Task',
                    style: widget.theme?.titleTextStyle ??
                        Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppPalette.textPrimary,
                            ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _titleController,
                decoration: _fieldDecoration('Title', icon: Icons.title_rounded),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _descriptionController,
                decoration: _fieldDecoration(
                  'Description (optional)',
                  icon: Icons.notes_rounded,
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              if (widget.visibility.showAssignee && !_isEditing) ...[
                const SizedBox(height: 20),
                const Text(
                  'Task Type',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppPalette.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _TaskTypeOption(
                        label: 'Self Task',
                        icon: Icons.person_outline,
                        selected: _taskType == TaskType.self,
                        color: primary,
                        onTap: () => setState(() {
                          _taskType = TaskType.self;
                          _selectedAssignee = null;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TaskTypeOption(
                        label: 'Assign Task',
                        icon: Icons.group_outlined,
                        selected: _taskType == TaskType.assigned,
                        color: AppPalette.accent,
                        onTap: () => setState(() {
                          _taskType = TaskType.assigned;
                        }),
                      ),
                    ),
                  ],
                ),
                if (_taskType == TaskType.assigned) ...[
                  const SizedBox(height: 14),
                  DropdownButtonFormField<Assignee>(
                    value: _selectedAssignee,
                    decoration: _fieldDecoration(
                      'Assign to',
                      icon: Icons.assignment_ind_outlined,
                    ),
                    items: widget.assignees
                        .where((a) => a.id != widget.currentUser?.id)
                        .map(
                          (a) => DropdownMenuItem(
                            value: a,
                            child: Text(a.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedAssignee = v),
                  ),
                ],
              ],
              if (widget.visibility.showDueDate) ...[
                const SizedBox(height: 14),
                Material(
                  color: AppPalette.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    leading: Icon(Icons.calendar_month_rounded, color: primary),
                    title: Text(
                      _dueDate == null
                          ? 'Set due date'
                          : 'Due: ${_formatDate(_dueDate!)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    trailing: _dueDate != null
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () => setState(() => _dueDate = null),
                          )
                        : null,
                    onTap: _pickDueDate,
                  ),
                ),
              ],
              if (widget.visibility.showPriority) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: AppConstants.priorityLevels.map((p) {
                    final selected = _priority == p;
                    final color = AppPalette.priorityColor(p);
                    return ChoiceChip(
                      label: Text(p[0].toUpperCase() + p.substring(1)),
                      selected: selected,
                      selectedColor: color.withValues(alpha: 0.2),
                      labelStyle: TextStyle(
                        color: selected ? color : AppPalette.textSecondary,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: selected ? color : Colors.grey.shade300,
                      ),
                      onSelected: (v) => setState(() => _priority = v ? p : null),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                style: widget.theme?.addButtonStyle ??
                    FilledButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                onPressed: _submit,
                child: Text(
                  _isEditing ? 'Save Changes' : 'Create Task',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Title is required'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    if (_taskType == TaskType.assigned && _selectedAssignee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a person to assign'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final user = widget.currentUser;
    final task = TodoEntity(
      id: widget.existingTask?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      isCompleted: widget.existingTask?.isCompleted ?? false,
      createdAt: widget.existingTask?.createdAt ?? DateTime.now(),
      dueDate: _dueDate,
      priority: _priority,
      taskType: _isEditing
          ? (widget.existingTask?.taskType ?? TaskType.self)
          : _taskType,
      createdBy: widget.existingTask?.createdBy ?? user?.id,
      createdByName: widget.existingTask?.createdByName ?? user?.name,
      assignedTo: _taskType == TaskType.assigned
          ? _selectedAssignee?.id
          : widget.existingTask?.assignedTo,
      assignedToName: _taskType == TaskType.assigned
          ? _selectedAssignee?.name
          : widget.existingTask?.assignedToName,
    );

    widget.onSubmit(task);
    Navigator.of(context).pop();
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _TaskTypeOption extends StatelessWidget {
  const _TaskTypeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color.withValues(alpha: 0.12) : AppPalette.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : Colors.grey.shade300,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? color : AppPalette.textSecondary),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? color : AppPalette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
