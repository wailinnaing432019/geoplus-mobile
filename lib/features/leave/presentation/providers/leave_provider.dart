import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../data/datasources/leave_remote_datasource.dart';
import '../../data/repositories/leave_repository_impl.dart';
import '../../domain/entities/leave_request_entity.dart';
import '../../domain/repositories/leave_repository.dart';

final leaveRemoteDataSourceProvider = Provider<LeaveRemoteDataSource>((ref) {
  return LeaveRemoteDataSource(ref.watch(dioClientProvider));
});

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) {
  return LeaveRepositoryImpl(ref.watch(leaveRemoteDataSourceProvider));
});

class LeaveState {
  const LeaveState({
    this.leaves = const [],
    this.leaveTypes = const [],
    this.balances,
    this.errorMessage,
    this.isSubmitting = false,
  });

  final List<LeaveRequestEntity> leaves;
  final List<LeaveTypeEntity> leaveTypes;
  final LeaveBalanceEntity? balances;
  final String? errorMessage;
  final bool isSubmitting;

  LeaveState copyWith({
    List<LeaveRequestEntity>? leaves,
    List<LeaveTypeEntity>? leaveTypes,
    LeaveBalanceEntity? balances,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
  }) {
    return LeaveState(
      leaves: leaves ?? this.leaves,
      leaveTypes: leaveTypes ?? this.leaveTypes,
      balances: balances ?? this.balances,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class LeaveNotifier extends AsyncNotifier<LeaveState> {
  @override
  Future<LeaveState> build() async {
    final repo = ref.read(leaveRepositoryProvider);
    final res = await repo.getMyLeaves();
    final balRes = await repo.getLeaveBalances();
    final typesRes = await repo.getLeaveTypes();

    final balances = balRes.fold((_) => null, (b) => b);
    final leaveTypes = typesRes.fold(
      (_) => const <LeaveTypeEntity>[],
      (types) => types.where((t) => t.isActive).toList(),
    );

    return res.fold(
      (failure) => LeaveState(
        balances: balances,
        leaveTypes: leaveTypes,
        errorMessage: failure.message,
      ),
      (items) => LeaveState(
        leaves: items,
        balances: balances,
        leaveTypes: leaveTypes,
      ),
    );
  }

  Future<bool> submitLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    final current = state.asData?.value ?? const LeaveState();
    state = AsyncData(current.copyWith(isSubmitting: true, clearError: true));

    final repo = ref.read(leaveRepositoryProvider);
    final res = await repo.submitLeave(
      leaveType: leaveType,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
    );

    return res.fold(
      (failure) {
        state = AsyncData(
          current.copyWith(isSubmitting: false, errorMessage: failure.message),
        );
        return false;
      },
      (created) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            leaves: [created, ...current.leaves],
          ),
        );
        return true;
      },
    );
  }

  Future<bool> updateLeave({
    required String uuid,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    final current = state.asData?.value ?? const LeaveState();
    state = AsyncData(current.copyWith(isSubmitting: true, clearError: true));

    final repo = ref.read(leaveRepositoryProvider);
    final res = await repo.updateLeave(
      uuid: uuid,
      leaveType: leaveType,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
    );

    return res.fold(
      (failure) {
        state = AsyncData(
          current.copyWith(isSubmitting: false, errorMessage: failure.message),
        );
        return false;
      },
      (updated) {
        final nextList = current.leaves
            .map((e) => e.uuid == uuid ? updated : e)
            .toList();
        state = AsyncData(
          current.copyWith(isSubmitting: false, leaves: nextList),
        );
        return true;
      },
    );
  }

  Future<String?> cancelLeave(String uuid) async {
    final current = state.asData?.value ?? const LeaveState();
    state = AsyncData(current.copyWith(isSubmitting: true, clearError: true));

    final repo = ref.read(leaveRepositoryProvider);
    final res = await repo.cancelLeave(uuid: uuid);

    return res.fold(
      (failure) {
        state = AsyncData(
          current.copyWith(isSubmitting: false, errorMessage: failure.message),
        );
        return failure.message;
      },
      (_) {
        final nextList = current.leaves.where((e) => e.uuid != uuid).toList();
        state = AsyncData(
          current.copyWith(isSubmitting: false, leaves: nextList),
        );
        return null;
      },
    );
  }
}

final leaveProvider = AsyncNotifierProvider<LeaveNotifier, LeaveState>(
  LeaveNotifier.new,
);
