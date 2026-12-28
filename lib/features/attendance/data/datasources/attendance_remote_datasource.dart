import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/attendance_entity.dart';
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
    String? fieldWorkRemark,
    String? wifiBssid,
    String? photoPath,
  }) async {
    final formMap = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'is_mocked': isMocked ? 1 : 0,
      'is_field_work': isFieldWork ? 1 : 0,
    };

    if (fieldWorkRemark != null && fieldWorkRemark.trim().isNotEmpty) {
      formMap['field_work_remark'] = fieldWorkRemark.trim();
    }

    if (wifiBssid != null && wifiBssid.trim().isNotEmpty) {
      formMap['wifi_bssid'] = wifiBssid.trim();
    }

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

  Future<AttendanceModel> qrCheckIn({
    required String qrToken,
    double? latitude,
    double? longitude,
    String? photoPath,
  }) async {
    final formMap = <String, dynamic>{
      'qr_token': qrToken,
      'latitude': ?latitude,
      'longitude': ?longitude,
    };

    if (photoPath != null && photoPath.isNotEmpty) {
      formMap['photo'] = await MultipartFile.fromFile(
        photoPath,
        filename: 'qr_checkin_selfie.jpg',
      );
    }

    final response = await _dioClient.postMultipart(
      ApiEndpoints.attendanceQrCheckIn,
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

  Future<AttendanceCalendarPayload> getMonthlyCalendar({
    required int year,
    required int month,
  }) async {
    final ym = '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';
    final response = await _dioClient.get(
      ApiEndpoints.attendanceCalendar,
      queryParameters: {'month': ym},
    );

    final envelope = response.data as Map<String, dynamic>;
    final data = envelope['data'] as Map<String, dynamic>? ?? const {};
    final summary = data['summary'] as Map<String, dynamic>? ?? const {};
    final rawDays = data['days'] as List<dynamic>? ?? const [];
    final rawRecords = data['records'] as List<dynamic>? ?? const [];

    return AttendanceCalendarPayload(
      month: (data['month'] as String?) ?? ym,
      periodLabel: (data['period_label'] as String?) ?? ym,
      today: (data['today'] as String?) ?? '',
      presentDays: (summary['present_days'] as num?)?.toInt() ?? 0,
      lateDays: (summary['late_days'] as num?)?.toInt() ?? 0,
      halfDays: (summary['half_days'] as num?)?.toInt() ?? 0,
      leaveDays: (summary['leave_days'] as num?)?.toInt() ?? 0,
      holidayOffDays: (summary['holiday_off_days'] as num?)?.toInt() ?? 0,
      absentDays: (summary['absent_days'] as num?)?.toInt() ?? 0,
      totalWorkHours: (summary['total_work_hours'] as num?)?.toDouble() ?? 0.0,
      days: rawDays
          .whereType<Map<String, dynamic>>()
          .map(AttendanceCalendarDayModel.fromJson)
          .toList(),
      records: rawRecords
          .whereType<Map<String, dynamic>>()
          .map(AttendanceModel.fromJson)
          .toList(),
    );
  }
}
