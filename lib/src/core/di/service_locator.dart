import 'package:get_it/get_it.dart';

import '../config/todo_config.dart';
import '../helpers/logger.dart';
import '../network/api_client.dart';
import '../storage/local_storage.dart';
import '../../data/datasource/todo_local_datasource.dart';
import '../../data/datasource/todo_remote_datasource.dart';
import '../../data/repositories/todo_repository_impl.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_assignees.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/task_messages.dart';
import '../../domain/usecases/update_task.dart';
import '../../offline/network_listener.dart';
import '../../offline/pending_action_queue.dart';
import '../../offline/sync_manager.dart';
import '../../presentation/bloc/todo_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> setupDependencies(TodoConfig config) async {
  if (sl.isRegistered<TodoConfig>()) {
    await sl.reset();
  }

  sl.registerSingleton<TodoConfig>(config);

  final localStorage = LocalStorage(
    boxName: config.hiveBoxName,
    pendingActionsBoxName: config.pendingActionsBoxName,
  );
  await localStorage.init();
  sl.registerSingleton<LocalStorage>(localStorage);

  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<TodoConfig>()));
  sl.registerLazySingleton<NetworkListener>(NetworkListener.new);

  sl.registerLazySingleton<TodoRemoteDataSource>(
    () => TodoRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<TodoLocalDataSource>(
    () => TodoLocalDataSource(sl<LocalStorage>()),
  );
  sl.registerLazySingleton<PendingActionQueue>(
    () => PendingActionQueue(sl<LocalStorage>()),
  );
  sl.registerLazySingleton<SyncManager>(
    () => SyncManager(
      queue: sl<PendingActionQueue>(),
      remoteDataSource: sl<TodoRemoteDataSource>(),
      networkListener: sl<NetworkListener>(),
    ),
  );

  sl.registerLazySingleton<TodoRepository>(
    () => TodoRepositoryImpl(
      config: sl<TodoConfig>(),
      remoteDataSource: sl<TodoRemoteDataSource>(),
      localDataSource: sl<TodoLocalDataSource>(),
      networkListener: sl<NetworkListener>(),
      pendingActionQueue: sl<PendingActionQueue>(),
      syncManager: sl<SyncManager>(),
      enableOfflineSync: config.enableOfflineSync,
    ),
  );

  sl.registerLazySingleton<GetTasks>(() => GetTasks(sl<TodoRepository>()));
  sl.registerLazySingleton<GetAssignees>(
    () => GetAssignees(sl<TodoRepository>()),
  );
  sl.registerLazySingleton<GetTaskMessages>(
    () => GetTaskMessages(sl<TodoRepository>()),
  );
  sl.registerLazySingleton<SendTaskMessage>(
    () => SendTaskMessage(sl<TodoRepository>()),
  );
  sl.registerLazySingleton<CreateTask>(() => CreateTask(sl<TodoRepository>()));
  sl.registerLazySingleton<UpdateTask>(() => UpdateTask(sl<TodoRepository>()));
  sl.registerLazySingleton<DeleteTask>(() => DeleteTask(sl<TodoRepository>()));

  sl.registerFactory<TodoBloc>(
    () => TodoBloc(
      getTasks: sl<GetTasks>(),
      createTask: sl<CreateTask>(),
      updateTask: sl<UpdateTask>(),
      deleteTask: sl<DeleteTask>(),
    ),
  );

  if (config.enableOfflineSync) {
    sl<SyncManager>().startAutoSync();
  }

  Logger.info('Dependencies registered successfully');
}

Future<void> resetDependencies() async {
  if (sl.isRegistered<LocalStorage>()) {
    await sl<LocalStorage>().close();
  }
  await sl.reset();
}
