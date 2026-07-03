import 'package:flutter/widgets.dart';

import '../domain/entities/todo_entity.dart';

/// Signature for custom task card builder.
typedef TaskCardBuilder = Widget Function(
  BuildContext context,
  TodoEntity task,
);

/// Signature for custom empty state builder.
typedef EmptyStateBuilder = Widget Function(BuildContext context);

/// Signature for custom loading builder.
typedef LoadingBuilder = Widget Function(BuildContext context);

/// Container for optional widget overrides.
class WidgetBuilders {
  const WidgetBuilders({
    this.taskBuilder,
    this.emptyBuilder,
    this.loadingBuilder,
  });

  final TaskCardBuilder? taskBuilder;
  final EmptyStateBuilder? emptyBuilder;
  final LoadingBuilder? loadingBuilder;
}
