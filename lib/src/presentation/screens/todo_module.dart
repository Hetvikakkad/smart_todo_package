import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/todo_config.dart';
import '../../core/di/service_locator.dart';
import '../../customization/todo_callbacks.dart';
import '../../customization/todo_visibility.dart';
import '../../customization/widget_builders.dart';
import '../../domain/entities/assignee_entity.dart';
import '../../domain/entities/todo_entity.dart';
import '../../domain/usecases/get_assignees.dart';
import '../bloc/todo_bloc.dart';
import '../screens/task_detail_screen.dart';
import '../theme/app_palette.dart';
import '../theme/todo_theme_data.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/animated_list_item.dart';
import '../widgets/empty_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/task_card.dart';

/// Main entry widget for the Todo module.
class TodoModule extends StatelessWidget {
  const TodoModule({
    super.key,
    this.title = 'Tasks',
    this.visibility = const TodoVisibility(),
    this.theme,
    this.callbacks,
    this.taskBuilder,
    this.widgetBuilders,
  });

  final String title;
  final TodoVisibility visibility;
  final TodoThemeData? theme;
  final TodoCallbacks? callbacks;
  final Widget Function(BuildContext context, TodoEntity task)? taskBuilder;
  final WidgetBuilders? widgetBuilders;

  @override
  Widget build(BuildContext context) {
    _ensureInitialized();

    return BlocProvider(
      create: (_) => TodoBloc(
        getTasks: sl(),
        createTask: sl(),
        updateTask: sl(),
        deleteTask: sl(),
        callbacks: callbacks,
      )..add(const LoadTodos()),
      child: _TodoModuleView(
        title: title,
        visibility: visibility,
        theme: theme,
        callbacks: callbacks,
        taskBuilder: taskBuilder ?? widgetBuilders?.taskBuilder,
        emptyBuilder: widgetBuilders?.emptyBuilder,
        loadingBuilder: widgetBuilders?.loadingBuilder,
      ),
    );
  }

  void _ensureInitialized() {
    if (!sl.isRegistered<TodoBloc>()) {
      throw StateError(
        'TodoPackage not initialized. Call TodoPackage.initialize() first.',
      );
    }
  }
}

class _TodoModuleView extends StatefulWidget {
  const _TodoModuleView({
    required this.title,
    required this.visibility,
    this.theme,
    this.callbacks,
    this.taskBuilder,
    this.emptyBuilder,
    this.loadingBuilder,
  });

  final String title;
  final TodoVisibility visibility;
  final TodoThemeData? theme;
  final TodoCallbacks? callbacks;
  final Widget Function(BuildContext context, TodoEntity task)? taskBuilder;
  final Widget Function(BuildContext context)? emptyBuilder;
  final Widget Function(BuildContext context)? loadingBuilder;

  @override
  State<_TodoModuleView> createState() => _TodoModuleViewState();
}

class _TodoModuleViewState extends State<_TodoModuleView>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  String? _selectedPriority;
  bool _searchExpanded = false;
  List<Assignee> _assignees = [];

  int get _tabCount {
    if (widget.visibility.showTaskTypeTabs) return 2;
    if (widget.visibility.showCompletedTab) return 2;
    return 1;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabCount, vsync: this);
    _tabController.addListener(_onTabChanged);
    _searchController.addListener(() => setState(() {}));
    _loadAssignees();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.visibility.showTaskTypeTabs) {
        context.read<TodoBloc>().add(const FilterTodos(taskType: 'self'));
      }
    });
  }

  Future<void> _loadAssignees() async {
    try {
      final list = await sl<GetAssignees>()();
      if (mounted) setState(() => _assignees = list);
    } catch (_) {}
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) return;
    _applyFilter(priority: _selectedPriority);
  }

  Color get _primary =>
      widget.theme?.primaryColor ?? AppPalette.primary;

  @override
  Widget build(BuildContext context) {
    final themed =
        widget.theme?.mergeWith(Theme.of(context)) ?? Theme.of(context);

    return Theme(
      data: themed,
      child: Scaffold(
        backgroundColor: AppPalette.surface,
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: AppPalette.backgroundGradient),
              ),
            ),
            Positioned(
              top: -80,
              right: -40,
              child: _GlowOrb(color: _primary.withValues(alpha: 0.22), size: 220),
            ),
            Positioned(
              top: 180,
              left: -60,
              child: _GlowOrb(
                color: AppPalette.accent.withValues(alpha: 0.14),
                size: 180,
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildHeader(),
                  if (widget.visibility.showSearch) _buildSearchBar(),
                  if (widget.visibility.showFilter) _buildFilterChips(),
                  Expanded(child: _buildBody()),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: widget.visibility.showAddTask
            ? _AnimatedFab(onPressed: _showAddSheet, color: _primary)
            : null,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello 👋',
                      style: TextStyle(
                        color: AppPalette.textSecondary.withValues(alpha: 0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: AppPalette.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ],
                ),
              ),
              BlocBuilder<TodoBloc, TodoState>(
                builder: (context, state) {
                  final todos = switch (state) {
                    TodoLoaded s => s.todos,
                    TodoUpdating s => s.previousTodos,
                    TodoDeleting s => s.previousTodos,
                    _ => <TodoEntity>[],
                  };
                  final total = todos.length;
                  final done = todos.where((t) => t.isCompleted).length;
                  final progress = total == 0 ? 0.0 : done / total;
                  return _ProgressRing(
                    progress: progress,
                    label: '$done/$total',
                    color: _primary,
                  );
                },
              ),
            ],
          ),
          if (widget.visibility.showTaskTypeTabs ||
              widget.visibility.showCompletedTab) ...[
            const SizedBox(height: 18),
            Container(
              height: 48,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppPalette.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppPalette.cardBorder),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  gradient: AppPalette.accentGlow,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: _primary.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: AppPalette.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
                tabs: widget.visibility.showTaskTypeTabs
                    ? const [
                        Tab(text: 'Self Tasks'),
                        Tab(text: 'Assigned'),
                      ]
                    : const [
                        Tab(text: 'Active'),
                        Tab(text: 'Completed'),
                      ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: AppPalette.cardLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _searchExpanded
                ? _primary.withValues(alpha: 0.55)
                : AppPalette.cardBorder,
          ),
          boxShadow: _searchExpanded
              ? [
                  BoxShadow(
                    color: _primary.withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          style: const TextStyle(color: AppPalette.textPrimary),
          onTap: () => setState(() => _searchExpanded = true),
          onTapOutside: (_) {
            _searchFocus.unfocus();
            setState(() => _searchExpanded = false);
          },
          decoration: InputDecoration(
            hintText: 'Find a task...',
            hintStyle: const TextStyle(color: AppPalette.textMuted),
            prefixIcon: Icon(Icons.search_rounded, color: _primary),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppPalette.textSecondary,
                    onPressed: () {
                      _searchController.clear();
                      context.read<TodoBloc>().add(const SearchTodos(''));
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onChanged: (query) {
            context.read<TodoBloc>().add(SearchTodos(query));
          },
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    const priorities = [
      (null, 'All', Icons.apps_rounded),
      ('low', 'Low', Icons.south_rounded),
      ('medium', 'Med', Icons.remove_rounded),
      ('high', 'High', Icons.north_rounded),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: priorities.map((item) {
          final value = item.$1;
          final selected = _selectedPriority == value;
          final color = value == null ? _primary : AppPalette.priorityColor(value);
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _FilterChip(
              label: item.$2,
              icon: item.$3,
              selected: selected,
              color: color,
              onTap: () {
                setState(() => _selectedPriority = selected ? null : value);
                _applyFilter(priority: selected ? null : value);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  void _applyFilter({String? priority}) {
    String? taskType;
    bool? isCompleted;
    if (widget.visibility.showTaskTypeTabs) {
      taskType = _tabController.index == 0 ? 'self' : 'assigned';
    } else if (widget.visibility.showCompletedTab) {
      isCompleted = _tabController.index == 1 ? true : false;
    }
    context.read<TodoBloc>().add(
          FilterTodos(
            isCompleted: isCompleted,
            priority: priority,
            taskType: taskType,
          ),
        );
  }

  void _openTaskDetail(TodoEntity task) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TaskDetailScreen(task: task, theme: widget.theme),
      ),
    );
  }

  Widget _buildBody() {
    return BlocConsumer<TodoBloc, TodoState>(
      listener: (context, state) {
        if (state is TodoLoaded &&
            state.filterTaskType == null &&
            widget.visibility.showTaskTypeTabs) {
          _applyFilter(priority: _selectedPriority);
        }
        if (state is TodoError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is TodoLoading || state is TodoCreating) {
          return widget.loadingBuilder?.call(context) ??
              LoadingWidget(theme: widget.theme);
        }
        if (state is TodoEmpty) {
          return widget.emptyBuilder?.call(context) ??
              EmptyWidget(theme: widget.theme);
        }
        if (state is TodoError && state.message.isNotEmpty) {
          final previous = context.read<TodoBloc>().state;
          if (previous is! TodoLoaded) {
            return _ErrorView(
              message: state.message,
              onRetry: () =>
                  context.read<TodoBloc>().add(const LoadTodos()),
            );
          }
        }
        if (state is TodoLoaded ||
            state is TodoUpdating ||
            state is TodoDeleting) {
          final todos = switch (state) {
            TodoLoaded s => s.todos,
            TodoUpdating s => s.previousTodos,
            TodoDeleting s => s.previousTodos,
            _ => <TodoEntity>[],
          };

          if (todos.isEmpty) {
            return widget.emptyBuilder?.call(context) ??
                EmptyWidget(theme: widget.theme);
          }

          return RefreshIndicator(
            color: _primary,
            onRefresh: () async {
              context.read<TodoBloc>().add(const RefreshTodos());
              await context.read<TodoBloc>().stream.firstWhere(
                    (s) => s is! TodoLoading,
                  );
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.only(bottom: 88, top: 4),
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final task = todos[index];
                final card = widget.taskBuilder != null
                    ? GestureDetector(
                        onTap: () =>
                            widget.callbacks?.onTaskTapped?.call(task),
                        child: widget.taskBuilder!(context, task),
                      )
                    : TaskCard(
                        task: task,
                        visibility: widget.visibility,
                        theme: widget.theme,
                        onTap: () => _openTaskDetail(task),
                        onToggle: () => context
                            .read<TodoBloc>()
                            .add(ToggleTodoStatus(task)),
                        onDelete: () => context
                            .read<TodoBloc>()
                            .add(DeleteTodo(task.id)),
                        onEdit: widget.visibility.showEditTask
                            ? () => _showEditSheet(task)
                            : () {},
                        onChat: widget.visibility.showTaskChat
                            ? () => _openTaskDetail(task)
                            : null,
                      );

                return AnimatedListItem(
                  index: index,
                  child: card,
                );
              },
            ),
          );
        }
        return widget.loadingBuilder?.call(context) ??
            LoadingWidget(theme: widget.theme);
      },
    );
  }

  void _showAddSheet() {
    final config = sl<TodoConfig>();
    AddTaskSheet.show(
      context,
      visibility: widget.visibility,
      theme: widget.theme,
      assignees: _assignees,
      currentUser: config.currentUser,
      onSubmit: (task) {
        context.read<TodoBloc>().add(CreateTodo(task));
      },
    );
  }

  void _showEditSheet(TodoEntity task) {
    final config = sl<TodoConfig>();
    AddTaskSheet.show(
      context,
      existingTask: task,
      visibility: widget.visibility,
      theme: widget.theme,
      assignees: _assignees,
      currentUser: config.currentUser,
      onSubmit: (updated) {
        context.read<TodoBloc>().add(UpdateTodo(updated));
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.18) : AppPalette.cardLight,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? color : AppPalette.cardBorder,
              width: selected ? 1.4 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? color : AppPalette.textMuted),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? color : AppPalette.textSecondary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedFab extends StatefulWidget {
  const _AnimatedFab({required this.onPressed, required this.color});

  final VoidCallback onPressed;
  final Color color;

  @override
  State<_AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<_AnimatedFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final glow = 0.25 + (_pulse.value < 0.5 ? _pulse.value : 1 - _pulse.value) * 0.2;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: glow),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        );
      },
      child: FloatingActionButton.extended(
        onPressed: widget.onPressed,
        backgroundColor: widget.color,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'New Task',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.progress,
    required this.label,
    required this.color,
  });

  final double progress;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppPalette.cardLight,
        border: Border.all(color: AppPalette.cardBorder),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: 4.5,
              backgroundColor: AppPalette.cardBorder,
              color: color,
              strokeCap: StrokeCap.round,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppPalette.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF3F1D24),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF7F1D1D)),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: Color(0xFFFF6B6B),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppPalette.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: AppPalette.primary,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
