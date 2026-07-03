/// Controls which UI features are visible in the Todo module.
class TodoVisibility {
  const TodoVisibility({
    this.showAddTask = true,
    this.showDeleteTask = true,
    this.showEditTask = true,
    this.showSearch = true,
    this.showFilter = true,
    this.showPriority = true,
    this.showDueDate = true,
    this.showCompletedTab = false,
    this.showTaskTypeTabs = true,
    this.showAssignee = true,
    this.showTaskChat = true,
  });

  final bool showAddTask;
  final bool showDeleteTask;
  final bool showEditTask;
  final bool showSearch;
  final bool showFilter;
  final bool showPriority;
  final bool showDueDate;
  final bool showCompletedTab;
  final bool showTaskTypeTabs;
  final bool showAssignee;
  final bool showTaskChat;

  TodoVisibility copyWith({
    bool? showAddTask,
    bool? showDeleteTask,
    bool? showEditTask,
    bool? showSearch,
    bool? showFilter,
    bool? showPriority,
    bool? showDueDate,
    bool? showCompletedTab,
    bool? showTaskTypeTabs,
    bool? showAssignee,
    bool? showTaskChat,
  }) {
    return TodoVisibility(
      showAddTask: showAddTask ?? this.showAddTask,
      showDeleteTask: showDeleteTask ?? this.showDeleteTask,
      showEditTask: showEditTask ?? this.showEditTask,
      showSearch: showSearch ?? this.showSearch,
      showFilter: showFilter ?? this.showFilter,
      showPriority: showPriority ?? this.showPriority,
      showDueDate: showDueDate ?? this.showDueDate,
      showCompletedTab: showCompletedTab ?? this.showCompletedTab,
      showTaskTypeTabs: showTaskTypeTabs ?? this.showTaskTypeTabs,
      showAssignee: showAssignee ?? this.showAssignee,
      showTaskChat: showTaskChat ?? this.showTaskChat,
    );
  }
}
