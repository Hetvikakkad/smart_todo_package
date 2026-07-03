import 'package:equatable/equatable.dart';

/// A chat message inside a task between participants.
class TaskMessage extends Equatable {
  const TaskMessage({
    required this.id,
    required this.taskId,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String taskId;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime createdAt;

  factory TaskMessage.fromJson(Map<String, dynamic> json) {
    return TaskMessage(
      id: json['id']?.toString() ?? '',
      taskId: json['taskId']?.toString() ?? json['task_id']?.toString() ?? '',
      senderId:
          json['senderId']?.toString() ?? json['sender_id']?.toString() ?? '',
      senderName: json['senderName'] as String? ??
          json['sender_name'] as String? ??
          'Unknown',
      message: json['message'] as String? ?? '',
      createdAt: DateTime.tryParse(
            json['createdAt']?.toString() ??
                json['created_at']?.toString() ??
                '',
          ) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'senderId': senderId,
        'senderName': senderName,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  List<Object?> get props =>
      [id, taskId, senderId, senderName, message, createdAt];
}
