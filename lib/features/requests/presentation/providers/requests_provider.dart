import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/requests_remote_datasource.dart';
import '../../data/repositories/requests_repository_impl.dart';
import '../../domain/entities/request_entities.dart';
import '../../domain/repositories/requests_repository.dart';

final requestsRemoteDataSourceProvider = Provider<RequestsRemoteDataSource>((ref) {
  return RequestsRemoteDataSource(ref.watch(dioClientProvider));
});

final requestsRepositoryProvider = Provider<RequestsRepository>((ref) {
  return RequestsRepositoryImpl(ref.watch(requestsRemoteDataSourceProvider));
});

class OvertimeState {
  const OvertimeState({
    this.items = const [],
    this.errorMessage,
    this.isSubmitting = false,
  });

  final List<OvertimeRequestEntity> items;
  final String? errorMessage;
  final bool isSubmitting;

  OvertimeState copyWith({
    List<OvertimeRequestEntity>? items,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
  }) {
    return OvertimeState(
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class OvertimeNotifier extends AsyncNotifier<OvertimeState> {
  @override
  Future<OvertimeState> build() async {
    final res = await ref.read(requestsRepositoryProvider).getOvertimeRequests();
    return res.fold(
      (f) => OvertimeState(errorMessage: f.message),
      (list) => OvertimeState(items: list),
    );
  }

  Future<bool> submit({
    required String date,
    required String startTime,
    required String endTime,
    required String reason,
  }) async {
    final current = state.asData?.value ?? const OvertimeState();
    state = AsyncData(current.copyWith(isSubmitting: true, clearError: true));
    final res = await ref.read(requestsRepositoryProvider).submitOvertime(
          date: date,
          startTime: startTime,
          endTime: endTime,
          reason: reason,
        );
    return res.fold(
      (f) {
        state = AsyncData(
          current.copyWith(isSubmitting: false, errorMessage: f.message),
        );
        return false;
      },
      (created) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            items: [created, ...current.items],
          ),
        );
        return true;
      },
    );
  }
}

final overtimeProvider = AsyncNotifierProvider<OvertimeNotifier, OvertimeState>(
  OvertimeNotifier.new,
);

class AdjustmentState {
  const AdjustmentState({
    this.items = const [],
    this.errorMessage,
    this.isSubmitting = false,
  });

  final List<AttendanceAdjustmentEntity> items;
  final String? errorMessage;
  final bool isSubmitting;

  AdjustmentState copyWith({
    List<AttendanceAdjustmentEntity>? items,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
  }) {
    return AdjustmentState(
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class AdjustmentNotifier extends AsyncNotifier<AdjustmentState> {
  @override
  Future<AdjustmentState> build() async {
    final res = await ref.read(requestsRepositoryProvider).getAdjustments();
    return res.fold(
      (f) => AdjustmentState(errorMessage: f.message),
      (list) => AdjustmentState(items: list),
    );
  }

  Future<bool> submit({
    required String date,
    String? requestedCheckIn,
    String? requestedCheckOut,
    required String reason,
  }) async {
    final current = state.asData?.value ?? const AdjustmentState();
    state = AsyncData(current.copyWith(isSubmitting: true, clearError: true));
    final res = await ref.read(requestsRepositoryProvider).submitAdjustment(
          date: date,
          requestedCheckIn: requestedCheckIn,
          requestedCheckOut: requestedCheckOut,
          reason: reason,
        );
    return res.fold(
      (f) {
        state = AsyncData(
          current.copyWith(isSubmitting: false, errorMessage: f.message),
        );
        return false;
      },
      (created) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            items: [created, ...current.items],
          ),
        );
        return true;
      },
    );
  }
}

final adjustmentProvider =
    AsyncNotifierProvider<AdjustmentNotifier, AdjustmentState>(
  AdjustmentNotifier.new,
);
