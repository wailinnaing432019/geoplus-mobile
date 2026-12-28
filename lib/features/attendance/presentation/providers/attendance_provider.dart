import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_info_plus/network_info_plus.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/providers/locale_provider.dart';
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
    this.fieldWorkRemark = '',
    this.isLoadingLocation = false,
    this.isSubmitting = false,
    this.hasPendingOfflineCheckIn = false,
    this.isSubscriptionExpired = false,
  });

  final AttendanceEntity? todayAttendance;
  final SecureLocationReading? locationReading;
  final double? distanceMeters;
  final String? locationError;
  final String? actionError;
  final String? actionSuccess;
  final bool isFieldWork;
  final String fieldWorkRemark;
  final bool isLoadingLocation;
  final bool isSubmitting;
  final bool hasPendingOfflineCheckIn;
  final bool isSubscriptionExpired;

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
    String? fieldWorkRemark,
    bool? isLoadingLocation,
    bool? isSubmitting,
    bool? hasPendingOfflineCheckIn,
    bool? isSubscriptionExpired,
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
      fieldWorkRemark: fieldWorkRemark ?? this.fieldWorkRemark,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      hasPendingOfflineCheckIn:
          hasPendingOfflineCheckIn ?? this.hasPendingOfflineCheckIn,
      isSubscriptionExpired:
          isSubscriptionExpired ?? this.isSubscriptionExpired,
    );
  }
}

class AttendanceDashboardNotifier
    extends AsyncNotifier<AttendanceDashboardState> {
  @override
  Future<AttendanceDashboardState> build() async {
    final s = AppStrings.of(ref.read(localeProvider));
    final repo = ref.read(attendanceRepositoryProvider);
    final queue = ref.read(offlineQueueServiceProvider);
    final todayRes = await repo.getTodayAttendance();

    var isSubExpired = false;
    var today = todayRes.fold<AttendanceEntity?>(
      (failure) {
        if (failure is SubscriptionExpiredFailure) {
          isSubExpired = true;
        }
        return null;
      },
      (val) => val,
    );
    var pending = await queue.loadPending();
    String? autoSyncMsg;

    if (today == null && pending != null && !isSubExpired) {
      final syncRes = await repo.checkIn(
        latitude: pending.latitude,
        longitude: pending.longitude,
        isMocked: pending.isMocked,
        isFieldWork: pending.isFieldWork,
        fieldWorkRemark: pending.fieldWorkRemark,
        wifiBssid: pending.wifiBssid,
        photoPath: pending.photoPath,
      );
      await syncRes.fold<Future<void>>(
        (failure) async {
          if (failure is SubscriptionExpiredFailure) {
            isSubExpired = true;
          }
        },
        (attendance) async {
          today = attendance;
          pending = null;
          autoSyncMsg = s.offlineSyncedSuccess;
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
      isSubscriptionExpired: isSubExpired,
    );
    return _fetchLocationIntoState(initial);
  }

  String _localizeLocationError(LocationSecurityException e, AppStrings s) {
    if (e.isMocked || e.issue == LocationSecurityIssue.fakeGpsDetected) {
      return s.fakeGpsBody;
    }
    return switch (e.issue) {
      LocationSecurityIssue.gpsDisabled => s.gpsDisabledError,
      LocationSecurityIssue.permissionDenied => s.gpsDeniedError,
      LocationSecurityIssue.permissionDeniedForever => s.gpsPermanentDeniedError,
      _ => e.message,
    };
  }

  Future<AttendanceDashboardState> _fetchLocationIntoState(
    AttendanceDashboardState base,
  ) async {
    final locationService = ref.read(locationSecurityServiceProvider);
    final s = AppStrings.of(ref.read(localeProvider));
    final user = ref.read(authProvider).asData?.value.user;
    final branch = user?.activeBranch;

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
        locationError: _localizeLocationError(e, s),
        clearDistance: true,
        isLoadingLocation: false,
      );
    } catch (_) {
      return base.copyWith(
        locationError: s.gpsFetchFailedMsg,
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

    await ref.read(authProvider.notifier).refreshProfile();
    final repo = ref.read(attendanceRepositoryProvider);
    final todayRes = await repo.getTodayAttendance();
    var isSubExpired = current.isSubscriptionExpired;
    final updatedToday = todayRes.fold<AttendanceEntity?>(
      (failure) {
        if (failure is SubscriptionExpiredFailure) {
          isSubExpired = true;
        }
        return current.todayAttendance;
      },
      (val) {
        isSubExpired = false;
        return val;
      },
    );

    final next = await _fetchLocationIntoState(
      current.copyWith(
        todayAttendance: updatedToday,
        isSubscriptionExpired: isSubExpired,
      ),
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
    state = AsyncData(
      current.copyWith(
        isFieldWork: value,
        fieldWorkRemark: value ? current.fieldWorkRemark : '',
      ),
    );
  }

  void setFieldWorkRemark(String value) {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    state = AsyncData(current.copyWith(fieldWorkRemark: value));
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
      final s = AppStrings.of(ref.read(localeProvider));
      state = AsyncData(
        current.copyWith(
          isSubmitting: false,
          actionError: _localizeLocationError(e, s),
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

    await ref.read(authProvider.notifier).refreshProfile();
    final s = AppStrings.of(ref.read(localeProvider));
    final repo = ref.read(attendanceRepositoryProvider);
    final remark = current.isFieldWork && current.fieldWorkRemark.trim().isNotEmpty
        ? current.fieldWorkRemark.trim()
        : null;
    String? wifiBssid;
    try {
      wifiBssid = await NetworkInfo().getWifiBSSID();
    } catch (_) {
      wifiBssid = null;
    }

    final result = await repo.checkIn(
      latitude: reading.latitude,
      longitude: reading.longitude,
      isMocked: reading.isMocked,
      isFieldWork: current.isFieldWork,
      fieldWorkRemark: remark,
      wifiBssid: wifiBssid,
      photoPath: photoPath,
    );

    await result.fold<Future<void>>(
      (failure) async {
        if (failure is NetworkFailure) {
          final queue = ref.read(offlineQueueServiceProvider);
          await queue.savePending(
            latitude: reading.latitude,
            longitude: reading.longitude,
            isMocked: reading.isMocked,
            isFieldWork: current.isFieldWork,
            fieldWorkRemark: remark,
            wifiBssid: wifiBssid,
            photoPath: photoPath,
          );
          state = AsyncData(
            current.copyWith(
              isSubmitting: false,
              locationReading: reading,
              hasPendingOfflineCheckIn: true,
              actionSuccess: s.offlineSavedSuccess,
            ),
          );
          return;
        }
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            locationReading: reading,
            isSubscriptionExpired: failure is SubscriptionExpiredFailure,
            actionError: failure is SubscriptionExpiredFailure
                ? s.subscriptionExpiredBanner
                : failure.message,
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
            isFieldWork: false,
            fieldWorkRemark: '',
            hasPendingOfflineCheckIn: false,
            isSubscriptionExpired: false,
            actionSuccess: s.checkedInSuccess,
          ),
        );
        ref.invalidate(attendanceHistoryProvider);
      },
    );
  }

  Future<void> syncPendingCheckIn() async {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    final s = AppStrings.of(ref.read(localeProvider));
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

    await ref.read(authProvider.notifier).refreshProfile();
    final repo = ref.read(attendanceRepositoryProvider);
    final result = await repo.checkIn(
      latitude: pending.latitude,
      longitude: pending.longitude,
      isMocked: pending.isMocked,
      isFieldWork: pending.isFieldWork,
      fieldWorkRemark: pending.fieldWorkRemark,
      wifiBssid: pending.wifiBssid,
      photoPath: pending.photoPath,
    );

    await result.fold<Future<void>>(
      (failure) async {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            isSubscriptionExpired: failure is SubscriptionExpiredFailure,
            actionError: failure is SubscriptionExpiredFailure
                ? s.subscriptionExpiredBanner
                : failure.message,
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
            isSubscriptionExpired: false,
            actionSuccess: s.offlineSyncedSuccess,
          ),
        );
        ref.invalidate(attendanceHistoryProvider);
      },
    );
  }

  Future<void> qrCheckIn({
    required String qrToken,
    String? photoPath,
  }) async {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    final s = AppStrings.of(ref.read(localeProvider));
    state = AsyncData(
      current.copyWith(
        isSubmitting: true,
        clearActionError: true,
        clearActionSuccess: true,
      ),
    );

    final repo = ref.read(attendanceRepositoryProvider);
    final result = await repo.qrCheckIn(
      qrToken: qrToken,
      latitude: current.locationReading?.latitude,
      longitude: current.locationReading?.longitude,
      photoPath: photoPath,
    );

    await result.fold<Future<void>>(
      (failure) async {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            isSubscriptionExpired: failure is SubscriptionExpiredFailure,
            actionError: failure is SubscriptionExpiredFailure
                ? s.subscriptionExpiredBanner
                : failure.message,
          ),
        );
      },
      (attendance) async {
        await ref.read(offlineQueueServiceProvider).clearPending();
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            todayAttendance: attendance,
            hasPendingOfflineCheckIn: false,
            isSubscriptionExpired: false,
            actionSuccess: s.qrCheckedInSuccess,
          ),
        );
        ref.invalidate(attendanceHistoryProvider);
      },
    );
  }

  Future<void> checkOut() async {
    final current = state.asData?.value ?? const AttendanceDashboardState();
    final s = AppStrings.of(ref.read(localeProvider));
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
          actionError: _localizeLocationError(e, s),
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

    await ref.read(authProvider.notifier).refreshProfile();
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
            isSubscriptionExpired: failure is SubscriptionExpiredFailure,
            actionError: failure is SubscriptionExpiredFailure
                ? s.subscriptionExpiredBanner
                : failure.message,
          ),
        );
      },
      (attendance) {
        state = AsyncData(
          current.copyWith(
            isSubmitting: false,
            locationReading: reading,
            todayAttendance: attendance,
            isSubscriptionExpired: false,
            actionSuccess: s.checkedOutSuccess,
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
    this.periodLabel = '',
    this.today = '',
    this.records = const [],
    this.calendarDays = const [],
    this.summaryPresentDays = 0,
    this.summaryLateDays = 0,
    this.summaryAbsentDays = 0,
    this.summaryLeaveDays = 0,
    this.summaryTotalHours = 0.0,
    this.errorMessage,
  });

  final int year;
  final int month;
  final String periodLabel;
  final String today;
  final List<AttendanceEntity> records;
  final List<AttendanceCalendarDayEntity> calendarDays;
  final int summaryPresentDays;
  final int summaryLateDays;
  final int summaryAbsentDays;
  final int summaryLeaveDays;
  final double summaryTotalHours;
  final String? errorMessage;

  int get presentCount =>
      calendarDays.isNotEmpty ? summaryPresentDays : records.where((r) => r.status == 'present').length;
  int get lateCount =>
      calendarDays.isNotEmpty ? summaryLateDays : records.where((r) => r.status == 'late').length;
  int get absentCount => summaryAbsentDays;
  int get leaveCount => summaryLeaveDays;
  int get halfDayCount => records.where((r) => r.status == 'half_day').length;
  int get totalWorkMinutes =>
      records.fold<int>(0, (sum, r) => sum + r.workMinutes);
}

class AttendanceHistoryNotifier extends AsyncNotifier<AttendanceHistoryState> {
  @override
  Future<AttendanceHistoryState> build() async {
    final now = DateTime.now();
    final startDay = ref.read(authProvider).asData?.value.user?.company?.payrollCycleStartDay ?? 1;
    final target = (startDay > 1 && now.day >= startDay)
        ? DateTime(now.year, now.month + 1, 1)
        : DateTime(now.year, now.month, 1);
    return _loadMonth(target.year, target.month);
  }

  Future<AttendanceHistoryState> _loadMonth(int year, int month) async {
    final repo = ref.read(attendanceRepositoryProvider);
    final result = await repo.getMonthlyCalendar(year: year, month: month);
    return result.fold(
      (failure) => AttendanceHistoryState(
        year: year,
        month: month,
        errorMessage: failure.message,
      ),
      (payload) => AttendanceHistoryState(
        year: year,
        month: month,
        periodLabel: payload.periodLabel,
        today: payload.today,
        records: payload.records,
        calendarDays: payload.days,
        summaryPresentDays: payload.presentDays,
        summaryLateDays: payload.lateDays,
        summaryAbsentDays: payload.absentDays,
        summaryLeaveDays: payload.leaveDays,
        summaryTotalHours: payload.totalWorkHours,
      ),
    );
  }

  Future<void> refresh() async {
    final current = state.asData?.value ??
        AttendanceHistoryState(
          year: DateTime.now().year,
          month: DateTime.now().month,
        );
    state = AsyncData(await _loadMonth(current.year, current.month));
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
