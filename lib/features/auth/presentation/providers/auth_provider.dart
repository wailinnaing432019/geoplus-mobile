import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/providers/core_providers.dart';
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
  @override
  Future<AuthState> build() async {
    final deviceInfo = ref.read(deviceInfoServiceProvider);
    final repo = ref.read(authRepositoryProvider);

    final deviceId = await deviceInfo.getDeviceId();
    final cachedUser = await repo.restoreCachedSession();

    if (cachedUser == null) {
      return AuthState(deviceId: deviceId);
    }

    final meResult = await repo.fetchMe();
    return meResult.fold(
      (failure) {
        if (failure is UnauthorizedFailure) {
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

  Future<void> logout() async {
    final current = state.asData?.value ?? const AuthState();
    state = AsyncData(current.copyWith(isSubmitting: true));

    final repo = ref.read(authRepositoryProvider);
    await repo.logout();

    state = AsyncData(
      AuthState(deviceId: current.deviceId),
    );
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
