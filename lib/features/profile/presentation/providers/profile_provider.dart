import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/profile_summary_entity.dart';
import '../../domain/repositories/profile_repository.dart';

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((ref) {
  return ProfileRemoteDataSource(
    dioClient: ref.watch(dioClientProvider),
    authRemoteDataSource: ref.watch(authRemoteDataSourceProvider),
    deviceInfoService: ref.watch(deviceInfoServiceProvider),
  );
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(ref.watch(profileRemoteDataSourceProvider));
});

class ProfileNotifier extends AsyncNotifier<ProfileSummaryEntity?> {
  @override
  Future<ProfileSummaryEntity?> build() async {
    final authState = ref.watch(authProvider).asData?.value;
    if (authState?.user == null) {
      return null;
    }

    final hardwareId = authState?.deviceId?.isNotEmpty == true
        ? authState!.deviceId!
        : await ref.read(deviceInfoServiceProvider).getDeviceId();

    return ProfileSummaryEntity(
      user: authState!.user!,
      hardwareDeviceId: hardwareId,
    );
  }

  Future<void> refresh() async {
    final repo = ref.read(profileRepositoryProvider);
    final result = await repo.getProfileSummary();
    await result.fold(
      (failure) async {},
      (summary) async {
        await ref.read(authProvider.notifier).updateUserLocal(summary.user);
        state = AsyncData(summary);
      },
    );
  }

  Future<String?> updateProfile({
    required String name,
    String? phone,
    String? avatarPath,
  }) async {
    final res = await ref.read(profileRepositoryProvider).updateProfile(
          name: name,
          phone: phone,
          avatarPath: avatarPath,
        );

    return res.fold(
      (failure) => failure.message,
      (updatedUser) async {
        await ref.read(authProvider.notifier).updateUserLocal(updatedUser);
        final current = state.asData?.value;
        if (current != null) {
          state = AsyncData(
            ProfileSummaryEntity(
              user: updatedUser,
              hardwareDeviceId: current.hardwareDeviceId,
            ),
          );
        }
        return null;
      },
    );
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final res = await ref.read(profileRepositoryProvider).changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
          newPasswordConfirmation: newPasswordConfirmation,
        );

    return res.fold((failure) => failure.message, (_) => null);
  }
}

final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, ProfileSummaryEntity?>(
  ProfileNotifier.new,
);
