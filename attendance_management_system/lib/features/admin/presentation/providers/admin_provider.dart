import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/data/models/user_model.dart';

// ─── Admin State ──────────────────────────────────────────────────────────

class AdminDashboardState {
  final int totalEmployees;
  final int presentCount;
  final int absentCount;
  final String attendanceRate;
  final List<UserEntity> employees;
  final bool isLoading;
  final String? error;

  const AdminDashboardState({
    this.totalEmployees = 0,
    this.presentCount = 0,
    this.absentCount = 0,
    this.attendanceRate = '0',
    this.employees = const [],
    this.isLoading = false,
    this.error,
  });

  AdminDashboardState copyWith({
    int? totalEmployees,
    int? presentCount,
    int? absentCount,
    String? attendanceRate,
    List<UserEntity>? employees,
    bool? isLoading,
    String? error,
  }) {
    return AdminDashboardState(
      totalEmployees: totalEmployees ?? this.totalEmployees,
      presentCount: presentCount ?? this.presentCount,
      absentCount: absentCount ?? this.absentCount,
      attendanceRate: attendanceRate ?? this.attendanceRate,
      employees: employees ?? this.employees,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ─── Admin Notifier ───────────────────────────────────────────────────────

class AdminNotifier extends StateNotifier<AdminDashboardState> {
  final DioClient _client;

  AdminNotifier(this._client) : super(const AdminDashboardState()) {
    refreshAll();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      getStats(),
      getEmployees(),
    ]);
  }

  Future<void> getStats() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _client.get(ApiConstants.adminDashboard);
      final data = response.data['data'];
      state = state.copyWith(
        totalEmployees: data['totalEmployees'],
        presentCount: data['presentCount'],
        absentCount: data['absentCount'],
        attendanceRate: data['attendanceRate'].toString(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> getEmployees() async {
    try {
      final response = await _client.get(ApiConstants.adminEmployees);
      final list = response.data['data']['data'] as List;
      final employees = list.map((e) => UserModel.fromJson(e)).toList();
      state = state.copyWith(employees: employees);
    } catch (e) {
      // Handle silently or update error
    }
  }

  Future<bool> updateEmployeeStatus(String id, bool isActive) async {
    try {
      await _client.patch(
        '${ApiConstants.adminEmployees}/$id/status',
        data: {'isActive': isActive},
      );
      await getEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEmployeeRole(String id, String role) async {
    try {
      await _client.patch(
        '${ApiConstants.adminEmployees}/$id/role',
        data: {'role': role},
      );
      await getEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEmployee(String id, Map<String, dynamic> data) async {
    try {
      await _client.patch('${ApiConstants.adminEmployees}/$id', data: data);
      await getEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteEmployee(String id) async {
    try {
      await _client.delete('${ApiConstants.adminEmployees}/$id');
      await getEmployees();
      await getStats();
      return true;
    } catch (e) {
      return false;
    }
  }
}

final adminProvider = StateNotifierProvider<AdminNotifier, AdminDashboardState>((ref) {
  final client = ref.watch(dioClientProvider);
  return AdminNotifier(client);
});
