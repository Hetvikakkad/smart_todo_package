import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../domain/entities/assignee_entity.dart';
import '../../domain/entities/task_message.dart';
import '../models/todo_model.dart';

/// Remote data source for Todo API operations.
class TodoRemoteDataSource {
  const TodoRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<TodoModel>> getTasks() async {
    final endpoint = _apiClient.config.endpoints.getTasks;
    final response = await _apiClient.get<List<TodoModel>>(
      endpoint,
      parser: _parseTaskList,
    );

    if (!response.success || response.data == null) {
      throw ApiException(
        message: response.message ?? 'Failed to fetch tasks',
        statusCode: response.statusCode,
      );
    }
    return response.data!;
  }

  Future<TodoModel> createTask(TodoModel task) async {
    final endpoint = _apiClient.config.endpoints.createTask;
    final response = await _apiClient.post<TodoModel>(
      endpoint,
      body: task.toJson(),
      parser: _parseSingleTask,
    );

    if (!response.success || response.data == null) {
      throw ApiException(
        message: response.message ?? 'Failed to create task',
        statusCode: response.statusCode,
      );
    }
    return response.data!;
  }

  Future<TodoModel> updateTask(TodoModel task) async {
    final endpoint = _apiClient.config.endpoints.updateTask;
    final response = await _apiClient.put<TodoModel>(
      endpoint,
      body: task.toJson(),
      parser: _parseSingleTask,
    );

    if (!response.success || response.data == null) {
      throw ApiException(
        message: response.message ?? 'Failed to update task',
        statusCode: response.statusCode,
      );
    }
    return response.data!;
  }

  Future<void> deleteTask(String id) async {
    final endpoint = _apiClient.config.endpoints.deleteTask;
    final response = await _apiClient.delete<void>(
      endpoint,
      body: {'id': id},
    );

    if (!response.success) {
      throw ApiException(
        message: response.message ?? 'Failed to delete task',
        statusCode: response.statusCode,
      );
    }
  }

  Future<List<Assignee>> getAssignees() async {
    final endpoint = _apiClient.config.endpoints.getAssignees;
    if (endpoint == null) {
      return _apiClient.config.assignees ?? [];
    }

    final response = await _apiClient.get<List<Assignee>>(
      endpoint,
      parser: _parseAssigneeList,
    );

    if (!response.success || response.data == null) {
      throw ApiException(
        message: response.message ?? 'Failed to fetch assignees',
        statusCode: response.statusCode,
      );
    }
    return response.data!;
  }

  Future<TodoModel> assignTask({
    required String taskId,
    required String assignedTo,
    String? assignedToName,
  }) async {
    final endpoint = _apiClient.config.endpoints.assignTask;
    if (endpoint == null) {
      throw const ApiException(
        message: 'Assign task endpoint is not configured',
      );
    }

    final response = await _apiClient.put<TodoModel>(
      endpoint,
      body: {
        'id': taskId,
        'assignedTo': assignedTo,
        if (assignedToName != null) 'assignedToName': assignedToName,
      },
      parser: _parseSingleTask,
    );

    if (!response.success || response.data == null) {
      throw ApiException(
        message: response.message ?? 'Failed to assign task',
        statusCode: response.statusCode,
      );
    }
    return response.data!;
  }

  Future<List<TaskMessage>> getTaskMessages(String taskId) async {
    final endpoint =
        '${_apiClient.config.endpoints.getTasks}/$taskId/messages';

    final response = await _apiClient.get<List<TaskMessage>>(
      endpoint,
      parser: _parseMessageList,
    );

    if (!response.success || response.data == null) {
      throw ApiException(
        message: response.message ?? 'Failed to fetch messages',
        statusCode: response.statusCode,
      );
    }
    return response.data!;
  }

  Future<TaskMessage> sendTaskMessage({
    required String taskId,
    required String senderId,
    required String senderName,
    required String message,
  }) async {
    final endpoint =
        '${_apiClient.config.endpoints.getTasks}/$taskId/messages';

    final response = await _apiClient.post<TaskMessage>(
      endpoint,
      body: {
        'taskId': taskId,
        'senderId': senderId,
        'senderName': senderName,
        'message': message,
      },
      parser: _parseSingleMessage,
    );

    if (!response.success || response.data == null) {
      throw ApiException(
        message: response.message ?? 'Failed to send message',
        statusCode: response.statusCode,
      );
    }
    return response.data!;
  }

  List<TaskMessage> _parseMessageList(dynamic data) {
    if (data is List) {
      return data
          .map((e) => TaskMessage.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => TaskMessage.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    return [];
  }

  TaskMessage _parseSingleMessage(dynamic data) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['data'] is Map) {
        return TaskMessage.fromJson(
            Map<String, dynamic>.from(map['data'] as Map));
      }
      return TaskMessage.fromJson(map);
    }
    throw const ApiException(message: 'Invalid message response format');
  }

  List<Assignee> _parseAssigneeList(dynamic data) {
    if (data is List) {
      return data
          .map((e) => Assignee.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => Assignee.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    return [];
  }

  List<TodoModel> _parseTaskList(dynamic data) {
    if (data is List) {
      return data
          .map((e) => TodoModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    if (data is Map && data['data'] is List) {
      return (data['data'] as List)
          .map((e) => TodoModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    return [];
  }

  TodoModel _parseSingleTask(dynamic data) {
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['data'] is Map) {
        return TodoModel.fromJson(
            Map<String, dynamic>.from(map['data'] as Map));
      }
      return TodoModel.fromJson(map);
    }
    throw const ApiException(message: 'Invalid task response format');
  }
}
