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
    if (widget.visibility.showTaskTypeTabs) {
      final type = _tabController.index == 0 ? 'self' : 'assigned';
      context.read<TodoBloc>().add(FilterTodos(taskType: type));
      return;
    }
    final isCompleted =
        widget.visibility.showCompletedTab ? _tabController.index == 1 : null;
    context.read<TodoBloc>().add(FilterTodos(isCompleted: isCompleted));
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
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppPalette.backgroundGradient,
          ),
          child: SafeArea(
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
        ),
        floatingActionButton: widget.visibility.showAddTask
            ? _AnimatedFab(
                onPressed: _showAddSheet,
                color: _primary,
              )
            : null,
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      decoration: BoxDecoration(
        gradient: AppPalette.headerGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    BlocBuilder<TodoBloc, TodoState>(
                      builder: (context, state) {
                        final count = switch (state) {
                          TodoLoaded s => s.todos.length,
                          TodoUpdating s => s.previousTodos.length,
                          TodoDeleting s => s.previousTodos.length,
                          _ => 0,
                        };
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            '$count tasks',
                            key: ValueKey(count),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.visibility.showTaskTypeTabs ||
              widget.visibility.showCompletedTab) ...[
            const SizedBox(height: 16),
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: _primary,
                unselectedLabelColor: Colors.white.withValues(alpha: 0.8),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _primary.withValues(alpha: _searchExpanded ? 0.15 : 0.06),
              blurRadius: _searchExpanded ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: _searchExpanded
                ? _primary.withValues(alpha: 0.4)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          onTap: () => setState(() => _searchExpanded = true),
          onTapOutside: (_) {
            _searchFocus.unfocus();
            setState(() => _searchExpanded = false);
          },
          decoration: InputDecoration(
            hintText: 'Search tasks...',
            hintStyle: TextStyle(color: Colors.grey.shade400),
            prefixIcon: Icon(Icons.search_rounded, color: _primary),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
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
    const priorities = ['low', 'medium', 'high'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _FilterChip(
            label: 'All',
            selected: _selectedPriority == null,
            color: _primary,
            onTap: () {
              setState(() => _selectedPriority = null);
              _applyFilter(priority: null);
            },
          ),
          ...priorities.map(
            (p) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _FilterChip(
                label: p[0].toUpperCase() + p.substring(1),
                selected: _selectedPriority == p,
                color: AppPalette.priorityColor(p),
                onTap: () {
                  final next = _selectedPriority == p ? null : p;
                  setState(() => _selectedPriority = next);
                  _applyFilter(priority: next);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _applyFilter({String? priority}) {
    String? taskType;
    bool? isCompleted;
    if (widget.visibility.showTaskTypeTabs) {
      taskType = _tabController.index == 0 ? 'self' : 'assigned';
    } else if (widget.visibility.showCompletedTab) {
      isCompleted = _tabController.index == 1;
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
          context.read<TodoBloc>().add(const FilterTodos(taskType: 'self'));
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
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: Material(
        color: selected ? color : Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: selected ? 2 : 0,
        shadowColor: color.withValues(alpha: 0.3),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? color : Colors.grey.shade300,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppPalette.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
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
      duration: const Duration(milliseconds: 2000),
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
        final scale = 1.0 + (_pulse.value < 0.5 ? _pulse.value * 0.04 : 0.0);
        return Transform.scale(scale: scale, child: child);
      },
      child: FloatingActionButton.extended(
        onPressed: widget.onPressed,
        backgroundColor: widget.color,
        elevation: 6,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Task',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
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
                color: const Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: Color(0xFFEF4444),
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
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
