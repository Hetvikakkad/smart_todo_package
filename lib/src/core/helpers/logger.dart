import 'package:flutter/foundation.dart';

/// Simple logger utility for debugging package internals.
class Logger {
  Logger._();

  static const String _tag = '[SmartTodo]';

  static void debug(String message) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('$_tag DEBUG: $message');
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('$_tag INFO: $message');
    }
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('$_tag ERROR: $message');
      if (error != null) {
        // ignore: avoid_print
        print('$_tag ERROR DETAIL: $error');
      }
      if (stackTrace != null) {
        // ignore: avoid_print
        print('$_tag STACK: $stackTrace');
      }
    }
  }
}
