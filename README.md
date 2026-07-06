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
- Optional authentication token (Bearer / custom header)
- Pub.dev ready

## Installation

```yaml
dependencies:
  smart_todo_package: ^1.2.2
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
```

## Optional authentication

Auth is **optional**. Skip token fields when your API is public.

### Optional token (send when available)

```dart
await TodoPackage.initialize(
  config: TodoConfig(
    baseUrl: 'https://api.example.com',
    currentUser: const TodoUser(id: 'u1', name: 'You'),
    authToken: 'your-jwt-token', // optional
    endpoints: const TodoEndpoints(
      getTasks: '/tasks',
      createTask: '/tasks',
      updateTask: '/tasks/update',
      deleteTask: '/tasks/delete',
    ),
  ),
);
```

### Compulsory token (required for every request)

```dart
await TodoPackage.initialize(
  config: TodoConfig(
    baseUrl: 'https://api.example.com',
    currentUser: const TodoUser(id: 'u1', name: 'You'),
    authToken: accessToken,
    requireAuth: true, // fails requests if token is missing
    endpoints: const TodoEndpoints(
      getTasks: '/tasks',
      createTask: '/tasks',
      updateTask: '/tasks/update',
      deleteTask: '/tasks/delete',
    ),
  ),
);
```

### Dynamic token (login / refresh)

```dart
await TodoPackage.initialize(
  config: TodoConfig(
    baseUrl: 'https://api.example.com',
    currentUser: const TodoUser(id: 'u1', name: 'You'),
    authTokenProvider: () => AuthService.instance.token,
    requireAuth: true,
    endpoints: const TodoEndpoints(
      getTasks: '/tasks',
      createTask: '/tasks',
      updateTask: '/tasks/update',
      deleteTask: '/tasks/delete',
    ),
  ),
);

// After login or refresh:
TodoPackage.updateAuthToken(newToken);

// On logout:
TodoPackage.updateAuthToken(null);
```

### Custom header / scheme

```dart
TodoConfig(
  // ...
  authToken: 'abc123',
  authHeaderName: 'X-Api-Key',
  authScheme: '', // send raw token, no "Bearer " prefix
)
```

## License

MIT
