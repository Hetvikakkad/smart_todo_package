# smart_todo_package

A production-ready, reusable Todo module for Flutter applications.

## Features

- Clean Architecture with BLoC pattern
- Dependency injection via GetIt
- Offline-first with Hive storage and auto-sync
- Animated modern UI with full theme customization
- Self Task vs Assigned Task support
- Assign tasks to other people
- In-task chat between creator and assignee
- Pub.dev ready

## Installation

```yaml
dependencies:
  smart_todo_package: ^1.1.0
```

## Usage

```dart
import 'package:smart_todo_package/smart_todo_package.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await TodoPackage.initialize(
    config: TodoConfig(
      baseUrl: 'https://api.example.com',
      currentUser: const TodoUser(
        id: 'u1',
        name: 'Your Name',
        email: 'you@example.com',
      ),
      endpoints: const TodoEndpoints(
        getTasks: '/tasks',
        createTask: '/tasks',
        updateTask: '/tasks/update',
        deleteTask: '/tasks/delete',
        getAssignees: '/users',
      ),
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: TodoModule(
        visibility: const TodoVisibility(
          showFilter: true,
          showTaskTypeTabs: true,
          showAssignee: true,
          showTaskChat: true,
        ),
        theme: const TodoThemeData(primaryColor: Colors.blue),
        callbacks: TodoCallbacks(
          onTaskCreated: (task) => print('Created: ${task.title}'),
        ),
      ),
    );
  }
}
```

## License

MIT
