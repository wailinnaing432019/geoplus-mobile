import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/request_entities.dart';

class RequestsRemoteDataSource {
  RequestsRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<List<OvertimeRequestEntity>> getOvertimeRequests() async {
    final response = await _dioClient.get(
      ApiEndpoints.overtimeRequests,
      queryParameters: {'per_page': 50},
    );
    final list = (response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(_parseOvertime).toList();
  }

  Future<OvertimeRequestEntity> submitOvertime({
    required String date,
    required String startTime,
    required String endTime,
    required String reason,
  }) async {
    final response = await _dioClient.post(
      ApiEndpoints.overtimeRequests,
      data: {
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'reason': reason,
      },
    );
    return _parseOvertime((response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>);
  }

  Future<List<AttendanceAdjustmentEntity>> getAdjustments() async {
    final response = await _dioClient.get(
      ApiEndpoints.attendanceAdjustments,
      queryParameters: {'per_page': 50},
    );
    final list = (response.data as Map<String, dynamic>)['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(_parseAdjustment).toList();
  }

  Future<AttendanceAdjustmentEntity> submitAdjustment({
    required String date,
    String? requestedCheckIn,
    String? requestedCheckOut,
    required String reason,
  }) async {
    final response = await _dioClient.post(
      ApiEndpoints.attendanceAdjustments,
      data: {
        'date': date,
        if (requestedCheckIn != null && requestedCheckIn.isNotEmpty)
          'requested_check_in': requestedCheckIn,
        if (requestedCheckOut != null && requestedCheckOut.isNotEmpty)
          'requested_check_out': requestedCheckOut,
        'reason': reason,
      },
    );
    return _parseAdjustment((response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>);
  }

  OvertimeRequestEntity _parseOvertime(Map<String, dynamic> j) {
    return OvertimeRequestEntity(
      uuid: (j['uuid'] as String?) ?? '',
      date: (j['date'] as String?) ?? '',
      startTime: (j['start_time'] as String?) ?? '',
      endTime: (j['end_time'] as String?) ?? '',
      hours: (j['hours'] as num?)?.toDouble() ?? 0,
      reason: (j['reason'] as String?) ?? '',
      status: (j['status'] as String?) ?? 'pending',
      rejectionNote: j['rejection_note'] as String?,
    );
  }

  AttendanceAdjustmentEntity _parseAdjustment(Map<String, dynamic> j) {
    return AttendanceAdjustmentEntity(
      uuid: (j['uuid'] as String?) ?? '',
      date: (j['date'] as String?) ?? '',
      requestedCheckIn: j['requested_check_in'] as String?,
      requestedCheckOut: j['requested_check_out'] as String?,
      reason: (j['reason'] as String?) ?? '',
      status: (j['status'] as String?) ?? 'pending',
      rejectionNote: j['rejection_note'] as String?,
    );
  }
}
