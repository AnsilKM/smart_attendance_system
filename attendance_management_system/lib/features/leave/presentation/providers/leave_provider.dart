import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/leave_entity.dart';

// ─── Provider State ───────────────────────────────────────────────────────

class LeaveState {
  final List<LeaveEntity> myLeaves;
  final List<LeaveEntity> pendingLeaves;
  final bool isLoading;
  final String? error;

  const LeaveState({
    this.myLeaves = const [],
    this.pendingLeaves = const [],
    this.isLoading = false,
    this.error,
  });

  LeaveState copyWith({
    List<LeaveEntity>? myLeaves,
    List<LeaveEntity>? pendingLeaves,
    bool? isLoading,
    String? error,
  }) {
    return LeaveState(
      myLeaves: myLeaves ?? this.myLeaves,
      pendingLeaves: pendingLeaves ?? this.pendingLeaves,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ─── Notifier ─────────────────────────────────────────────────────────────

class LeaveNotifier extends StateNotifier<LeaveState> {
  final DioClient _client;

  LeaveNotifier(this._client) : super(const LeaveState()) {
    getMyLeaves();
  }

  Future<void> getMyLeaves() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _client.get(ApiConstants.leaveHistory);
      final list = response.data['data'] as List;
      final leaves = list.map((e) => LeaveModel.fromJson(e)).toList();
      state = state.copyWith(myLeaves: leaves, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<bool> applyLeave({
    required DateTime startDate,
    required DateTime endDate,
    required String type,
    required String reason,
  }) async {
    AppLogger.event('Applying for Leave', {'type': type, 'startDate': startDate.toIso8601String()});
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _client.post(ApiConstants.applyLeave, data: {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'type': type,
        'reason': reason,
      });
      AppLogger.info('Leave application submitted successfully');
      await getMyLeaves(); // refresh
      return true;
    } catch (e) {
      AppLogger.error('Failed to apply for leave', e);
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<void> getPendingLeaves() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Endpoint to be created in ApiConstants: '/leave/pending'
      final response = await _client.get('/leave/pending'); 
      final list = response.data['data'] as List;
      final leaves = list.map((e) => LeaveModel.fromJson(e)).toList();
      state = state.copyWith(pendingLeaves: leaves, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<bool> reviewLeave(String leaveId, String status, {String? note}) async {
    AppLogger.event('Admin Leave Review', {'leaveId': leaveId, 'status': status});
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _client.patch('/leave/$leaveId/review', data: {
        'status': status,
        if (note != null) 'adminNote': note,
      });
      AppLogger.info('Leave request successfully $status');
      await getPendingLeaves(); // refresh admin view
      return true;
    } catch (e) {
      AppLogger.error('Failed to review leave', e);
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }
}

final leaveProvider = StateNotifierProvider<LeaveNotifier, LeaveState>((ref) {
  final client = ref.watch(dioClientProvider);
  return LeaveNotifier(client);
});
