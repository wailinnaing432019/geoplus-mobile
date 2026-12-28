import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

class LoginResponseDto {
  const LoginResponseDto({
    required this.user,
    required this.token,
  });

  final UserModel user;
  final String token;
}

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<LoginResponseDto> login({
    required String email,
    required String password,
    required String deviceId,
  }) async {
    final response = await _dioClient.post(
      ApiEndpoints.login,
      data: {
        'email': email,
        'password': password,
        'device_id': deviceId,
      },
    );

    final envelope = response.data as Map<String, dynamic>;
    final data = envelope['data'] as Map<String, dynamic>;

    return LoginResponseDto(
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: data['token'] as String,
    );
  }

  Future<void> logout() async {
    await _dioClient.post(ApiEndpoints.logout);
  }

  Future<UserModel> fetchMe() async {
    final response = await _dioClient.get(ApiEndpoints.me);
    final envelope = response.data as Map<String, dynamic>;
    return UserModel.fromJson(envelope['data'] as Map<String, dynamic>);
  }

  Future<String> forgotPassword({required String email}) async {
    final response = await _dioClient.post(
      ApiEndpoints.forgotPassword,
      data: {'email': email},
    );
    final envelope = response.data as Map<String, dynamic>;
    return (envelope['message'] as String?) ??
        'If that email is registered, a 6-digit reset code has been sent.';
  }

  Future<String> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _dioClient.post(
      ApiEndpoints.resetPassword,
      data: {
        'email': email,
        'code': code,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    final envelope = response.data as Map<String, dynamic>;
    return (envelope['message'] as String?) ?? 'Password reset successfully.';
  }

  Future<UserModel> updatePushPreferences({
    String? fcmToken,
    bool? pushAlertsEnabled,
  }) async {
    final response = await _dioClient.put(
      ApiEndpoints.pushToken,
      data: {
        'fcm_token': ?fcmToken,
        'platform': 'android',
        'push_alerts_enabled': ?pushAlertsEnabled,
      },
    );
    final envelope = response.data as Map<String, dynamic>;
    return UserModel.fromJson(envelope['data'] as Map<String, dynamic>);
  }
}
