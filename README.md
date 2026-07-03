# smart_todo_package

A production-ready, reusable Todo module for Flutter applications.

## Features

- Clean Architecture with BLoC pattern
- Dependency injection via GetIt
- Offline-first with Hive storage and auto-sync
- Fully customizable UI, theme, and feature visibility
- Pub.dev ready

## Installation

```yaml
dependencies:
  smart_todo_package: ^1.0.0
```

## Usage

```dart
import 'package:smart_todo_package/smart_todo_package.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await TodoPackage.initialize(
    config: TodoConfig(
      baseUrl: 'https://api.example.com',
      headers: {
        'Authorization': 'Bearer token',
      },
      endpoints: TodoEndpoints(
        getTasks: '/tasks',
        createTask: '/tasks/create',
        updateTask: '/tasks/update',
        deleteTask: '/tasks/delete',
      ),
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: TodoModule(
        visibility: const TodoVisibility(showFilter: true),
        theme: const TodoThemeData(primaryColor: Colors.blue),
        callbacks: TodoCallbacks(
          onTaskCreated: (task) => print('Created: ${task.title}'),
        ),
        taskBuilder: (context, task) => MyCustomTaskCard(task),
      ),
    );
  }
}
```

## License

MIT
