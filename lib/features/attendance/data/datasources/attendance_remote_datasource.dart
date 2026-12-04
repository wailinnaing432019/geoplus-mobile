import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/attendance_model.dart';

class AttendanceRemoteDataSource {
  AttendanceRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<AttendanceModel?> getTodayAttendance() async {
    final response = await _dioClient.get(ApiEndpoints.attendanceToday);
    final envelope = response.data as Map<String, dynamic>;
    final rawData = envelope['data'];
    if (rawData is! Map<String, dynamic>) {
      return null;
    }
    return AttendanceModel.fromJson(rawData);
  }

  Future<AttendanceModel> checkIn({
    required double latitude,
    required double longitude,
    required bool isMocked,
    required bool isFieldWork,
    String? photoPath,
  }) async {
    final formMap = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'is_mocked': isMocked ? 1 : 0,
      'is_field_work': isFieldWork ? 1 : 0,
    };

    if (photoPath != null && photoPath.isNotEmpty) {
      formMap['photo'] = await MultipartFile.fromFile(
        photoPath,
        filename: 'checkin_selfie.jpg',
      );
    }

    final response = await _dioClient.postMultipart(
      ApiEndpoints.attendanceCheckIn,
      formData: FormData.fromMap(formMap),
    );

    final envelope = response.data as Map<String, dynamic>;
    return AttendanceModel.fromJson(envelope['data'] as Map<String, dynamic>);
  }

  Future<AttendanceModel> checkOut({
    required double latitude,
    required double longitude,
    required bool isMocked,
  }) async {
    final response = await _dioClient.post(
      ApiEndpoints.attendanceCheckOut,
      data: {
        'latitude': latitude,
        'longitude': longitude,
        'is_mocked': isMocked,
      },
    );

    final envelope = response.data as Map<String, dynamic>;
    return AttendanceModel.fromJson(envelope['data'] as Map<String, dynamic>);
  }

  Future<List<AttendanceModel>> getMonthlyHistory({
    required int year,
    required int month,
  }) async {
    final response = await _dioClient.get(
      ApiEndpoints.attendanceHistory,
      queryParameters: {
        'year': year,
        'month': month,
        'per_page': 50,
      },
    );

    final envelope = response.data as Map<String, dynamic>;
    final list = envelope['data'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(AttendanceModel.fromJson)
        .toList();
  }
}
