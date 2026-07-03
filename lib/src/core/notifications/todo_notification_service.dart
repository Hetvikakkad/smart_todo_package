/// Abstract contract for local notifications (integration-ready).
///
/// Host apps can implement this and wire it during initialization
/// when notification support is needed.
abstract class TodoNotificationService {
  /// Schedule a reminder for a task due date.
  Future<void> scheduleReminder({
    required String taskId,
    required String title,
    required DateTime dueDate,
  });

  /// Cancel a scheduled reminder for a task.
  Future<void> cancelReminder(String taskId);

  /// Show an immediate notification (e.g. sync completed).
  Future<void> showNotification({
    required String title,
    required String body,
  });
}
