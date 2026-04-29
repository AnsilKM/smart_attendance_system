/// Application-wide constants
abstract class AppConstants {
  // ── App Info ──────────────────────────────────────────────────────────
  static const String appName = 'SmartTrack';
  static const String appVersion = '1.0.0';

  // ── Hive Box Names ───────────────────────────────────────────────────
  static const String userBox = 'user_box';
  static const String attendanceBox = 'attendance_box';
  static const String leaveBox = 'leave_box';
  static const String settingsBox = 'settings_box';

  // ── Secure Storage Keys ──────────────────────────────────────────────
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';

  // ── GPS Config ───────────────────────────────────────────────────────
  static const double defaultGeofenceRadius = 100.0; // meters
  static const int locationTimeout = 15; // seconds

  // ── Face Detection Config ────────────────────────────────────────────
  static const double faceConfidenceThreshold = 0.85;
  static const int maxFaceDetectionRetries = 3;

  // ── Attendance Config ────────────────────────────────────────────────
  static const int lateThresholdMinutes = 15; // minutes after shift start

  // ── Offline Sync ─────────────────────────────────────────────────────
  static const int syncRetryMaxAttempts = 3;
  static const int syncIntervalSeconds = 30;

  // ── Pagination ───────────────────────────────────────────────────────
  static const int defaultPageSize = 20;
}
