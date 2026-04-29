import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/attendance/presentation/screens/main_navigation_screen.dart';
import '../../features/attendance/presentation/screens/geofence_settings_screen.dart';
import '../../features/attendance/presentation/screens/face_scanner_screen.dart';
import '../../features/attendance/presentation/screens/attendance_history_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_leave_review_screen.dart';
import '../../features/admin/presentation/screens/employee_list_screen.dart';
import '../../features/admin/presentation/screens/employee_detail_screen.dart';
import '../../features/leave/presentation/screens/leave_screen.dart';

// Route name constants
abstract class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String employeeHome = '/home';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminLeaveApproval = '/admin/leave';
  static const String locationSettings = '/admin/settings/location';
  static const String attendance = '/attendance';
  static const String checkIn = '/attendance/check-in';
  static const String calendar = '/attendance/calendar';
  static const String leave = '/leave';
  static const String applyLeave = '/leave/apply';
  static const String profile = '/profile';
  static const String faceScanner = '/face-scanner';
  static const String changePassword = '/profile/change-password';
  static const String forgotPassword = '/forgot-password';
  static const String notifications = '/notifications';
  static const String employeeList = '/admin/employees';
  static const String employeeDetail = '/admin/employees/:id';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isInitial = authState.status == AuthStatus.initial ||
          authState.status == AuthStatus.loading;

      // Still checking session — stay on splash
      if (isInitial && state.matchedLocation == AppRoutes.splash) return null;

      // Redirect authenticated users away from auth pages
      if (isAuthenticated) {
        final isOnAuth = state.matchedLocation == AppRoutes.login ||
            state.matchedLocation == AppRoutes.register ||
            state.matchedLocation == AppRoutes.splash;
        if (isOnAuth) {
          return authState.user?.isAdmin == true
              ? AppRoutes.adminDashboard
              : AppRoutes.employeeHome;
        }
      }

      // Redirect unauthenticated users to login
      if (!isAuthenticated && authState.status == AuthStatus.unauthenticated) {
        final isOnAuth = state.matchedLocation == AppRoutes.login ||
            state.matchedLocation == AppRoutes.register ||
            state.matchedLocation == AppRoutes.forgotPassword;
        if (!isOnAuth) return AppRoutes.login;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) =>
            _buildPage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) => _buildPage(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        pageBuilder: (context, state) =>
            _buildPage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: 'forgot-password',
        pageBuilder: (context, state) =>
            _buildPage(state, const ForgotPasswordScreen()),
      ),
      // Employee home (With Bottom Navigation)
      GoRoute(
        path: AppRoutes.employeeHome,
        name: 'employee-home',
        pageBuilder: (context, state) => _buildPage(
          state,
          const MainNavigationScreen(),
        ),
      ),
      // Admin geofence settings
      GoRoute(
        path: AppRoutes.locationSettings,
        name: 'geofence-settings',
        pageBuilder: (context, state) => _buildPage(
          state,
          const GeofenceSettingsScreen(),
        ),
      ),
      // Face Scanner
      GoRoute(
        path: AppRoutes.faceScanner,
        name: 'face-scanner',
        pageBuilder: (context, state) => _buildPage(
          state,
          const FaceScannerScreen(),
        ),
      ),
      // Attendance History
      GoRoute(
        path: AppRoutes.calendar,
        name: 'attendance-history',
        pageBuilder: (context, state) => _buildPage(
          state,
          const AttendanceHistoryScreen(),
        ),
      ),
      // Profile
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        pageBuilder: (context, state) => _buildPage(
          state,
          const ProfileScreen(),
        ),
      ),
      // Change Password
      GoRoute(
        path: AppRoutes.changePassword,
        name: 'change-password',
        pageBuilder: (context, state) => _buildPage(
          state,
          const ChangePasswordScreen(),
        ),
      ),
      // Admin dashboard
      GoRoute(
        path: AppRoutes.adminDashboard,
        name: 'admin-dashboard',
        pageBuilder: (context, state) => _buildPage(
          state,
          const AdminDashboardScreen(),
        ),
      ),
      // Admin Leave Review
      GoRoute(
        path: AppRoutes.adminLeaveApproval,
        name: 'admin-leave',
        pageBuilder: (context, state) => _buildPage(
          state,
          const AdminLeaveReviewScreen(),
        ),
      ),
      // Employee List
      GoRoute(
        path: AppRoutes.employeeList,
        name: 'employee-list',
        pageBuilder: (context, state) =>
            _buildPage(state, const EmployeeListScreen()),
      ),
      // Employee Detail
      GoRoute(
        path: '/admin/employees/:id',
        name: 'employee-detail',
        pageBuilder: (context, state) => _buildPage(
          state,
          EmployeeDetailScreen(employeeId: state.pathParameters['id']!),
        ),
      ),
      // Leave Screen
      GoRoute(
        path: AppRoutes.leave,
        name: 'leave',
        pageBuilder: (context, state) => _buildPage(
          state,
          const LeaveScreen(),
        ),
      ),
    ],
    errorPageBuilder: (context, state) => _buildPage(
      state,
      Scaffold(
        body: Center(
          child: Text('Page not found: ${state.error?.message ?? "Unknown"}'),
        ),
      ),
    ),
  );
});

/// Default transition page
CustomTransitionPage<void> _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
  );
}
