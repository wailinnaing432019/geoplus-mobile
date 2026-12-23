import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/security/location_security_service.dart';
import '../../../../core/services/offline_attendance_queue_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/attendance_remote_datasource.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';

final offlineQueueServiceProvider = Provider<OfflineAttendanceQueueService>((ref) {
  return OfflineAttendanceQueueService();
});

final attendanceRemoteDataSourceProvider = Provider<AttendanceRemoteDataSource>((ref) {
  return AttendanceRemoteDataSource(ref.watch(dioClientProvider));
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepositoryImpl(ref.watch(attendanceRemoteDataSourceProvider));
});

class AttendanceDashboardState {
  const AttendanceDashboardState({
    this.todayAttendance,
    this.locationReading,
    this.distanceMeters,
    this.locationError,
    this.actionError,
    this.actionSuccess,
    this.isFieldWork = false,
    this.isLoadingLocation = false,
    this.isSubmitting = false,
    this.hasPendingOfflineCheckIn = false,
  });

  final AttendanceEntity? todayAttendance;
  final SecureLocationReading? locationReading;
  final double? distanceMeters;
  final String? locationError;
  final String? actionError;
  final String? actionSuccess;
  final bool isFieldWork;
  final bool isLoadingLocation;
  final bool isSubmitting;
  final bool hasPendingOfflineCheckIn;

  bool get isFakeGpsDetected => locationReading?.isMocked ?? false;

  AttendanceDashboardState copyWith({
    AttendanceEntity? todayAttendance,
    bool clearToday = false,
    SecureLocationReading? locationReading,
    double? distanceMeters,
    bool clearDistance = false,
    String? locationError,
    bool clearLocationError = false,
    String? actionError,
    bool clearActionError = false,
    String? actionSuccess,
    bool clearActionSuccess = false,
    bool? isFieldWork,
    bool? isLoadingLocation,
    bool? isSubmitting,
    bool? hasPendingOfflineCheckIn,
  }) {
    return AttendanceDashboardState(
      todayAttendance:
          clearToday ? null : (todayAttendance ?? this.todayAttendance),
      locationReading: locationReading ?? this.locationReading,
      distanceMeters:
          clearDistance ? null : (distanceMeters ?? this.distanceMeters),
      locationError:
          clearLocationError ? null : (locationError ?? this.locationError),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      actionSuccess:
          clearActionSuccess ? null : (actionSuccess ?? this.actionSuccess),
      isFieldWork: isFieldWork ?? this.isFieldWork,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      hasPendingOfflineCheckIn:
          hasPendingOfflineCheckIn ?? this.hasPendingOfflineCheckIn,
    );
  }
}

class AttendanceDashboardNotifier
    extends AsyncNotifier<AttendanceDashboardState> {
  @override
  Future<AttendanceDashboardState> build() async {
    final repo = ref.read(attendanceRepositoryProvider);
    final queue = ref.read(offlineQueueServiceProvider);
    final todayRes = await repo.getTodayAttendance();

    var today = todayRes.fold<AttendanceEntity?>((_) => null, (val) => val);
    var pending = await queue.loadPending();
    String? autoSyncMsg;

    if (today == null && pending != null) {
      final syncRes = await repo.checkIn(
        latitude: pending.latitude,
        longitude: pending.longitude,
        isMocked: pending.isMocked,
        isFieldWork: pending.isFieldWork,
        photoPath: pending.photoPath,
      );
      syncRes.fold(
        (_) {},
        (attendance) async {
          today = attendance;
          pending = null;
          autoSyncMsg = 'Offline check-in synced successfully!';
          await queue.clearPending();
        },
      );
    } else if (today != null && pending != null) {
      await queue.clearPending();
      pending = null;
    }

    final initial = AttendanceDashboardState(
      todayAttendance: today,
      hasPendingOfflineCheckIn: pending != null,
      actionSuccess: autoSyncMsg,
    );
    return _fetchLocationIntoState(initial);
  }

  Future<AttendanceDashboardState> _fetchLocationIntoState(
    AttendanceDashboardState base,
  ) async {
    final locationService = ref.read(locationSecurityServiceProvider);
    final user = ref.read(authProvider).asData?.value.user;
    final branch = user?.branch;

    try {
      final reading = await locationService.getCurrentLocation();
      double? distance;
      if (branch != null) {
        distance = locationService.calculateDistanceMeters(
          startLat: reading.latitude,
          startLng: reading.longitude,
          endLat: branch.latitude,
          endLng: branch.longitude,
        );
      }

      return base.copyWith(
        locationReading: reading,
        distanceMeters: distance,
        clearLocationError: true,
        isLoadingLocation: false,
      );
    } on LocationSecurityException catch (e) {
      return base.copyWith(
        locationError: e.message,
        clearDistance: true,
        isLoadingLocation: false,
      );
    } catch (e) {
      return base.copyWith(
        locationError: 'Failed to retrieve GPS coordinates.',
        clearDistance: true,
        isLoadingLocation: false,
      );
    }
  }

  Future<void> refreshAll() async {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    state = AsyncData(
      current.copyWith(
        isLoadingLocation: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );

    final repo = ref.read(attendanceRepositoryProvider);
    final todayRes = await repo.getTodayAttendance();
    final updatedToday = todayRes.fold<AttendanceEntity?>(
      (_) => current.todayAttendance,
      (val) => val,
    );

    final next = await _fetchLocationIntoState(
      current.copyWith(todayAttendance: updatedToday),
    );
    state = AsyncData(next);
  }

  Future<void> refreshLocation() async {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    state = AsyncData(current.copyWith(isLoadingLocation: true));
    final next = await _fetchLocationIntoState(current);
    state = AsyncData(next);
  }

  void toggleFieldWork(bool value) {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    state = AsyncData(current.copyWith(isFieldWork: value));
  }

  Future<void> checkIn({String? photoPath}) async {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    state = AsyncData(
      current.copyWith(
        isSubmitting: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );

    final locationService = ref.read(locationSecurityServiceProvider);
    late final SecureLocationReading reading;

    try {
      reading = await locationService.getVerifiedLocationOrThrow();
    } on LocationSecurityException catch (e) {
      state = AsyncData(
        current.copyWith(
          isSubmitting: false,
          actionError: e.message,
          locationReading: e.isMocked
              ? SecureLocationReading(
                  latitude: current.locationReading?.latitude ?? 0,
                  longitude: current.locationReading?.longitude ?? 0,
                  accuracyMeters: 0,
                  isMocked: true,
                )
              : current.locationReading,
        ),
      );
      return;
    }

    final repo = ref.read(attendanceRepositoryProvider);
    final result = await repo.checkIn(
      latitude: reading.latitude,
      longitude: reading.longitude,
      isMocked: reading.isMocked,
      isFieldWork: current.isFieldWork,
      photoPath: photoPath,
    );

    result.fold(
      (failure) async {
        if (failure is NetworkFailure) {
          final queue = ref.read(offlineQueueServiceProvider);
          await queue.savePending(
            latitude: reading.latitude,
            longitude: reading.longitude,
            isMocked: reading.isMocked,
            isFieldWork: current.isFieldWork,
            photoPath: photoPath,
          );
          state = AsyncData(
            current.copyWith(
              isSubmitting: false,
              locationReading: reading,
              hasPendingOfflineCheckIn: true,
              actionSuccess:
                  'No internet — Check-in saved offline and will sync when online.',
            ),
          );
          return;
        }
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            locationReading: reading,
            actionError: failure.message,
          ),
        );
      },
      (attendance) async {
        await ref.read(offlineQueueServiceProvider).clearPending();
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            locationReading: reading,
            todayAttendance: attendance,
            hasPendingOfflineCheckIn: false,
            actionSuccess: 'Checked in successfully!',
          ),
        );
        ref.invalidate(attendanceHistoryProvider);
      },
    );
  }

  Future<void> syncPendingCheckIn() async {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    final queue = ref.read(offlineQueueServiceProvider);
    final pending = await queue.loadPending();
    if (pending == null) {
      state = AsyncData(current.copyWith(hasPendingOfflineCheckIn: false));
      return;
    }

    state = AsyncData(
      current.copyWith(
        isSubmitting: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );

    final repo = ref.read(attendanceRepositoryProvider);
    final result = await repo.checkIn(
      latitude: pending.latitude,
      longitude: pending.longitude,
      isMocked: pending.isMocked,
      isFieldWork: pending.isFieldWork,
      photoPath: pending.photoPath,
    );

    result.fold(
      (failure) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            actionError: failure.message,
          ),
        );
      },
      (attendance) async {
        await queue.clearPending();
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            todayAttendance: attendance,
            hasPendingOfflineCheckIn: false,
            actionSuccess: 'Offline check-in synced successfully!',
          ),
        );
        ref.invalidate(attendanceHistoryProvider);
      },
    );
  }

  Future<void> checkOut() async {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    state = AsyncData(
      current.copyWith(
        isSubmitting: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );

    final locationService = ref.read(locationSecurityServiceProvider);
    late final SecureLocationReading reading;

    try {
      reading = await locationService.getVerifiedLocationOrThrow();
    } on LocationSecurityException catch (e) {
      state = AsyncData(
        current.copyWith(isSubmitting: false, actionError: e.message),
      );
      return;
    }

    final repo = ref.read(attendanceRepositoryProvider);
    final result = await repo.checkOut(
      latitude: reading.latitude,
      longitude: reading.longitude,
      isMocked: reading.isMocked,
    );

    result.fold(
      (failure) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            locationReading: reading,
            actionError: failure.message,
          ),
        );
      },
      (attendance) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            locationReading: reading,
            todayAttendance: attendance,
            actionSuccess: 'Checked out successfully!',
          ),
        );
        ref.invalidate(attendanceHistoryProvider);
      },
    );
  }
}

final attendanceDashboardProvider = AsyncNotifierProvider<
    AttendanceDashboardNotifier, AttendanceDashboardState>(
  AttendanceDashboardNotifier.new,
);

class AttendanceHistoryState {
  const AttendanceHistoryState({
    required this.year,
    required this.month,
    this.records = const [],
    this.errorMessage,
  });

  final int year;
  final int month;
  final List<AttendanceEntity> records;
  final String? errorMessage;

  int get presentCount => records.where((r) => r.status == 'present').length;
  int get lateCount => records.where((r) => r.status == 'late').length;
  int get halfDayCount => records.where((r) => r.status == 'half_day').length;
  int get totalWorkMinutes =>
      records.fold<int>(0, (sum, r) => sum + r.workMinutes);
}

class AttendanceHistoryNotifier extends AsyncNotifier<AttendanceHistoryState> {
  @override
  Future<AttendanceHistoryState> build() async {
    final now = DateTime.now();
    return _loadMonth(now.year, now.month);
  }

  Future<AttendanceHistoryState> _loadMonth(int year, int month) async {
    final repo = ref.read(attendanceRepositoryProvider);
    final result = await repo.getMonthlyHistory(year: year, month: month);
    return result.fold(
      (failure) => AttendanceHistoryState(
        year: year,
        month: month,
        errorMessage: failure.message,
      ),
      (records) => AttendanceHistoryState(
        year: year,
        month: month,
        records: records,
      ),
    );
  }

  Future<void> changeMonth(int delta) async {
    final current = state.asData?.value ??
        AttendanceHistoryState(
          year: DateTime.now().year,
          month: DateTime.now().month,
        );
    final target = DateTime(current.year, current.month + delta, 1);
    state = const AsyncLoading();
    state = AsyncData(await _loadMonth(target.year, target.month));
  }
}

final attendanceHistoryProvider =
    AsyncNotifierProvider<AttendanceHistoryNotifier, AttendanceHistoryState>(
  AttendanceHistoryNotifier.new,
);
