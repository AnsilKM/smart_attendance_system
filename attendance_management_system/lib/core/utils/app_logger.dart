import 'package:flutter/foundation.dart';

/// A simple formatted logger wrapper
class AppLogger {
  static void info(String message) {
    if (kDebugMode) {
      debugPrint('🔵 [INFO] $message');
    }
  }

  static void event(String eventName, [Map<String, dynamic>? data]) {
    if (kDebugMode) {
      debugPrint('🟢 [EVENT: $eventName] ${data != null ? '- Data: $data' : ''}');
    }
  }

  static void warning(String message) {
    if (kDebugMode) {
      debugPrint('🟠 [WARNING] $message');
    }
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('🔴 [ERROR] $message');
      if (error != null) debugPrint('Exception: $error');
      if (stackTrace != null) debugPrint('StackTrace: $stackTrace');
    }
  }
}
