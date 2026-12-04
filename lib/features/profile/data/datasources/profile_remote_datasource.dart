import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/security/device_info_service.dart';
import '../../../auth/data/datasources/auth_remote_datasource.dart';
import '../../../auth/data/models/user_model.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource({
    required this.dioClient,
    required this.authRemoteDataSource,
    required this.deviceInfoService,
  });

  final DioClient dioClient;
  final AuthRemoteDataSource authRemoteDataSource;
  final DeviceInfoService deviceInfoService;

  Future<(UserModel, String)> fetchProfileAndDeviceId() async {
    final user = await authRemoteDataSource.fetchMe();
    final hardwareId = await deviceInfoService.getDeviceId();
    return (user, hardwareId);
  }

  Future<UserModel> updateProfile({
    required String name,
    String? phone,
    String? avatarPath,
  }) async {
    final map = <String, dynamic>{
      '_method': 'PUT',
      'name': name,
      'phone': ?phone,
      if (avatarPath != null && avatarPath.isNotEmpty)
        'avatar': await MultipartFile.fromFile(avatarPath),
    };

    final response = await dioClient.postMultipart(
      ApiEndpoints.updateProfile,
      formData: FormData.fromMap(map),
    );
    final envelope = response.data as Map<String, dynamic>;
    return UserModel.fromJson(envelope['data'] as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    await dioClient.put(
      ApiEndpoints.changePassword,
      data: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPasswordConfirmation,
      },
    );
  }
}
