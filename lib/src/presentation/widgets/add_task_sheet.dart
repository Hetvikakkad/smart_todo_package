import 'package:flutter/material.dart';

import '../../core/config/todo_config.dart';
import '../../core/constants/app_constants.dart';
import '../../core/di/service_locator.dart';
import '../../customization/todo_visibility.dart';
import '../../domain/entities/assignee_entity.dart';
import '../../domain/entities/task_type.dart';
import '../../domain/entities/todo_entity.dart';
import '../../domain/usecases/get_assignees.dart';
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
      builder: (ctx) {
        final media = MediaQuery.of(ctx);
        return Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: media.size.height * 0.9,
            ),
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
      },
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
  List<Assignee> _assignees = [];
  bool _loadingAssignees = false;
  String? _assigneeError;
  String? _formError;

  List<Assignee> get _availableAssignees => _assignees
      .where((a) => a.id != widget.currentUser?.id)
      .toList();

  @override
  void initState() {
    super.initState();
    _assignees = List.from(widget.assignees);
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
    if (widget.visibility.showAssignee) {
      _loadAssignees();
    }
  }

  Future<void> _loadAssignees() async {
    setState(() {
      _loadingAssignees = true;
      _assigneeError = null;
    });
    try {
      final users = await sl<GetAssignees>()();
      if (!mounted) return;
      setState(() {
        _assignees = users;
        _loadingAssignees = false;
        if (_selectedAssignee != null &&
            !_availableAssignees.any((a) => a.id == _selectedAssignee!.id)) {
          _selectedAssignee = null;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingAssignees = false;
        _assigneeError = 'Could not load users';
        if (_assignees.isEmpty && widget.assignees.isNotEmpty) {
          _assignees = widget.assignees;
        }
      });
    }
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
      fillColor: AppPalette.surfaceElevated,
      labelStyle: const TextStyle(color: AppPalette.textSecondary),
      prefixIconColor: AppPalette.textSecondary,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppPalette.cardBorder),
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
        decoration: BoxDecoration(
          color: AppPalette.cardLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: AppPalette.cardBorder),
          boxShadow: [
            BoxShadow(
              color: AppPalette.primary.withValues(alpha: 0.2),
              blurRadius: 28,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppPalette.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppPalette.accentGlow,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.35),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isEditing
                              ? Icons.edit_rounded
                              : Icons.add_task_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        _isEditing ? 'Edit Task' : 'New Task',
                        style: widget.theme?.titleTextStyle ??
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppPalette.textPrimary,
                                ),
                      ),
                    ],
                  ),
                  if (_formError != null) ...[
                    const SizedBox(height: 12),
                    _FormAlert(
                      message: _formError!,
                      onDismiss: () => setState(() => _formError = null),
                    ),
                  ],
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              TextField(
                controller: _titleController,
                style: const TextStyle(color: AppPalette.textPrimary),
                decoration: _fieldDecoration('Title', icon: Icons.title_rounded),
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) {
                  if (_formError != null) {
                    setState(() => _formError = null);
                  }
                },
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _descriptionController,
                style: const TextStyle(color: AppPalette.textPrimary),
                decoration: _fieldDecoration(
                  'Description (optional)',
                  icon: Icons.notes_rounded,
                ),
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
              ),
              if (widget.visibility.showAssignee && !_isEditing) ...[
                const SizedBox(height: 20),
                const Text(
                  'Task Type',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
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
                          if (_assignees.isEmpty) _loadAssignees();
                        }),
                      ),
                    ),
                  ],
                ),
                if (_taskType == TaskType.assigned) ...[
                  const SizedBox(height: 14),
                  if (_loadingAssignees)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    )
                  else if (_availableAssignees.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppPalette.cardBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              size: 20, color: Colors.orange.shade700),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _assigneeError ??
                                  'No users available. Start the mock server.',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppPalette.textSecondary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            onPressed: _loadAssignees,
                          ),
                        ],
                      ),
                    )
                  else
                    DropdownButtonFormField<Assignee>(
                      key: ValueKey(_selectedAssignee?.id ?? 'assignee-none'),
                      initialValue: _selectedAssignee,
                      isExpanded: true,
                      isDense: true,
                      dropdownColor: AppPalette.cardLight,
                      style: const TextStyle(
                        color: AppPalette.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppPalette.textSecondary,
                      ),
                      decoration: _fieldDecoration(
                        'Assign to',
                        icon: Icons.assignment_ind_outlined,
                      ),
                      hint: const Text(
                        'Select a person',
                        style: TextStyle(
                          color: AppPalette.textMuted,
                          fontSize: 14,
                          height: 1.2,
                        ),
                      ),
                      selectedItemBuilder: (context) => _availableAssignees
                          .map(
                            (a) => Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                a.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      items: _availableAssignees
                          .map(
                            (a) => DropdownMenuItem(
                              value: a,
                              child: Text(
                                a.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() {
                        _selectedAssignee = v;
                        if (_formError != null) _formError = null;
                      }),
                    ),
                ],
              ],
              if (widget.visibility.showDueDate) ...[
                const SizedBox(height: 14),
                Material(
                  color: AppPalette.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppPalette.cardBorder),
                    ),
                    leading: Icon(Icons.calendar_month_rounded, color: primary),
                    title: Text(
                      _dueDate == null
                          ? 'Set due date'
                          : 'Due: ${_formatDate(_dueDate!)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppPalette.textPrimary,
                      ),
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
                      backgroundColor: AppPalette.surfaceElevated,
                      side: BorderSide(
                        color: selected ? color : AppPalette.cardBorder,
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
            ],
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
      setState(() => _formError = 'Title is required');
      return;
    }

    if (_taskType == TaskType.assigned && _selectedAssignee == null) {
      setState(() => _formError = 'Please select a person to assign');
      return;
    }

    setState(() => _formError = null);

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

class _FormAlert extends StatelessWidget {
  const _FormAlert({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF3F1D24),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFFF6B6B),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFFFF8A8A),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: const Icon(Icons.close_rounded, size: 18),
              color: const Color(0xFFFF8A8A),
              onPressed: onDismiss,
            ),
          ],
        ),
      ),
    );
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
      color: selected
          ? color.withValues(alpha: 0.16)
          : AppPalette.surfaceElevated,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : AppPalette.cardBorder,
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
