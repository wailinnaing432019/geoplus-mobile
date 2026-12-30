import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/services/push_notification_service.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../engagement/presentation/providers/engagement_provider.dart';
import '../../../leave/presentation/providers/leave_provider.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../../payroll/presentation/screens/my_payslips_screen.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../../profile/presentation/screens/my_documents_screen.dart';
import '../../../requests/presentation/providers/requests_provider.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthState {
  const AuthState({
    this.user,
    this.deviceId,
    this.errorFailure,
    this.isSubmitting = false,
  });

  final UserEntity? user;
  final String? deviceId;
  final Failure? errorFailure;
  final bool isSubmitting;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    UserEntity? user,
    bool clearUser = false,
    String? deviceId,
    Failure? errorFailure,
    bool clearError = false,
    bool? isSubmitting,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      deviceId: deviceId ?? this.deviceId,
      errorFailure: clearError ? null : (errorFailure ?? this.errorFailure),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.watch(dioClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    storageService: ref.watch(secureStorageServiceProvider),
    deviceInfoService: ref.watch(deviceInfoServiceProvider),
  );
});

class AuthNotifier extends AsyncNotifier<AuthState> {
  void _invalidateUserScopedProviders() {
    ref.invalidate(attendanceDashboardProvider);
    ref.invalidate(attendanceHistoryProvider);
    ref.invalidate(leaveProvider);
    ref.invalidate(overtimeProvider);
    ref.invalidate(adjustmentProvider);
    ref.invalidate(notificationsProvider);
    ref.invalidate(profileProvider);
    ref.invalidate(myDocumentsProvider);
    ref.invalidate(announcementsProvider);
    ref.invalidate(holidaysProvider);
    ref.invalidate(rulesProvider);
    ref.invalidate(directoryProvider);
    ref.invalidate(myPayslipsProvider);
  }

  Future<void> forceLogoutOnUnauthorized() async {
    final current = state.asData?.value ?? const AuthState();
    await ref.read(secureStorageServiceProvider).clearAuthSession();
    await ref.read(pushNotificationServiceProvider).clearSession();
    if (current.isAuthenticated) {
      state = AsyncData(
        AuthState(
          deviceId: current.deviceId,
          errorFailure: const UnauthorizedFailure(
            'Your session has expired. Please sign in again.',
          ),
        ),
      );
    }
    _invalidateUserScopedProviders();
  }

  @override
  Future<AuthState> build() async {
    ref.read(dioClientProvider).onUnauthorized = forceLogoutOnUnauthorized;
    final deviceInfo = ref.read(deviceInfoServiceProvider);
    final repo = ref.read(authRepositoryProvider);

    final deviceId = await deviceInfo.getDeviceId();
    final cachedUser = await repo.restoreCachedSession();

    if (cachedUser == null) {
      return AuthState(deviceId: deviceId);
    }

    final meResult = await repo.fetchMe();
    return meResult.fold(
      (failure) async {
        if (failure is UnauthorizedFailure) {
          await ref.read(secureStorageServiceProvider).clearAuthSession();
          return AuthState(deviceId: deviceId);
        }
        return AuthState(user: cachedUser, deviceId: deviceId);
      },
      (freshUser) => AuthState(user: freshUser, deviceId: deviceId),
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final current = state.asData?.value ?? const AuthState();
    state = AsyncData(current.copyWith(isSubmitting: true, clearError: true));

    final repo = ref.read(authRepositoryProvider);
    final result = await repo.login(email: email.trim(), password: password);

    result.fold(
      (failure) {
        state = AsyncData(
          current.copyWith(isSubmitting: false, errorFailure: failure),
        );
      },
      (user) {
        _invalidateUserScopedProviders();
        state = AsyncData(
          current.copyWith(
            user: user,
            isSubmitting: false,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> refreshProfile() async {
    final current = state.asData?.value ?? const AuthState();
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.fetchMe();
    result.fold(
      (_) {},
      (user) {
        state = AsyncData(current.copyWith(user: user));
      },
    );
  }

  Future<void> updateUserLocal(UserEntity user) async {
    final current = state.asData?.value ?? const AuthState();
    if (user is UserModel) {
      await ref
          .read(secureStorageServiceProvider)
          .saveUserJson(jsonEncode(user.toJson()));
    }
    state = AsyncData(current.copyWith(user: user));
  }

  Future<bool> setPushAlertsEnabled(bool enabled) async {
    final current = state.asData?.value ?? const AuthState();
    final repo = ref.read(authRepositoryProvider);
    final res = await repo.updatePushPreferences(pushAlertsEnabled: enabled);
    return res.fold(
      (_) => false,
      (updated) {
        state = AsyncData(current.copyWith(user: updated));
        return true;
      },
    );
  }

  Future<void> logout() async {
    final current = state.asData?.value ?? const AuthState();
    state = AsyncData(current.copyWith(isSubmitting: true));

    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    await ref.read(pushNotificationServiceProvider).clearSession();

    state = AsyncData(
      AuthState(deviceId: current.deviceId),
    );
    _invalidateUserScopedProviders();
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
