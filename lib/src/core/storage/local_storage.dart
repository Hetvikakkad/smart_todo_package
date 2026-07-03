import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';
import '../helpers/logger.dart';

/// Abstraction over Hive for local key-value storage.
class LocalStorage {
  LocalStorage({
    required this.boxName,
    required this.pendingActionsBoxName,
  });

  final String boxName;
  final String pendingActionsBoxName;

  Box<dynamic>? _box;
  Box<dynamic>? _pendingBox;

  /// Initializes Hive and opens required boxes.
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<dynamic>(boxName);
    _pendingBox = await Hive.openBox<dynamic>(pendingActionsBoxName);
    Logger.info('LocalStorage initialized');
  }

  Box<dynamic> get box {
    if (_box == null || !_box!.isOpen) {
      throw StateError('LocalStorage not initialized. Call init() first.');
    }
    return _box!;
  }

  Box<dynamic> get pendingBox {
    if (_pendingBox == null || !_pendingBox!.isOpen) {
      throw StateError('Pending actions box not initialized.');
    }
    return _pendingBox!;
  }

  Future<void> saveTodos(List<Map<String, dynamic>> todos) async {
    await box.put(AppConstants.todosCacheKey, todos);
  }

  List<Map<String, dynamic>> getTodos() {
    final data = box.get(AppConstants.todosCacheKey);
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  Future<void> savePendingActions(List<Map<String, dynamic>> actions) async {
    await pendingBox.put(AppConstants.pendingActionsKey, actions);
  }

  List<Map<String, dynamic>> getPendingActions() {
    final data = pendingBox.get(AppConstants.pendingActionsKey);
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  Future<void> clearPendingActions() async {
    await pendingBox.delete(AppConstants.pendingActionsKey);
  }

  Future<void> close() async {
    await _box?.close();
    await _pendingBox?.close();
  }
}
