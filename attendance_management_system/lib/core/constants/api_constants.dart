/// API endpoint constants
abstract class ApiConstants {
  // ── Base URL ──────────────────────────────────────────────────────────
  /// Physical device on local WiFi — Mac's IP: 192.168.1.40
  static const String baseUrl = 'http://192.168.1.40:3000/api';
  // static const String baseUrl = 'http://10.0.2.2:3000/api'; // Android emulator
  // static const String baseUrl = 'http://localhost:3000/api'; // iOS simulator
  // static const String baseUrl = 'https://your-production-domain.com/api'; // Production

  static const int connectTimeout = 30000; // ms
  static const int receiveTimeout = 30000; // ms

  // ── Auth Endpoints ────────────────────────────────────────────────────
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String logoutAll = '/auth/logout-all';
  static const String changePassword = '/auth/change-password';
  static const String me = '/auth/me';

  // ── Attendance Endpoints ──────────────────────────────────────────────
  static const String checkIn = '/attendance/check-in';
  static const String checkOut = '/attendance/check-out';
  static const String attendanceHistory = '/attendance/history';

  // Geofence Endpoints
  static const String geofences = '/geofences';
  static const String attendanceToday = '/attendance/today';
  static const String attendanceCalendar = '/attendance/calendar';

  // ── Leave Endpoints ───────────────────────────────────────────────────
  static const String applyLeave = '/leave/apply';
  static const String leaveHistory = '/leave/history';
  static const String leaveBalance = '/leave/balance';
  static const String leaveDetails = '/leave';

  // ── Admin Endpoints ───────────────────────────────────────────────────
  static const String adminEmployees = '/admin/employees';
  static const String adminAttendance = '/admin/attendance';
  static const String adminLeaveApproval = '/admin/leave';
  static const String adminDashboard = '/admin/dashboard-stats';
  static const String adminGeofences = '/admin/geofences';
  static const String adminReports = '/admin/reports';

  // ── Face Endpoints ────────────────────────────────────────────────────
  static const String faceRegister = '/face/register';
  static const String faceVerify = '/face/verify';

  // ── User Endpoint ─────────────────────────────────────────────────────
  static const String updateProfile = '/auth/profile';
  static const String uploadAvatar = '/users/avatar';
}
