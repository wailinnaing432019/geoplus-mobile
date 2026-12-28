import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/user_model.dart';
import '../models/leave_request_model.dart';
import '../models/leave_type_model.dart';

class LeaveRemoteDataSource {
  LeaveRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<List<LeaveRequestModel>> getMyLeaves() async {
    final response = await _dioClient.get(
      ApiEndpoints.leaves,
      queryParameters: {'per_page': 50},
    );
    final envelope = response.data as Map<String, dynamic>;
    final list = envelope['data'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LeaveRequestModel.fromJson)
        .toList();
  }

  Future<LeaveRequestModel> submitLeave({
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    final response = await _dioClient.post(
      ApiEndpoints.leaves,
      data: {
        'leave_type': leaveType,
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
      },
    );
    final envelope = response.data as Map<String, dynamic>;
    return LeaveRequestModel.fromJson(envelope['data'] as Map<String, dynamic>);
  }

  Future<LeaveRequestModel> updateLeave({
    required String uuid,
    required String leaveType,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    final response = await _dioClient.put(
      '${ApiEndpoints.leaves}/$uuid',
      data: {
        'leave_type': leaveType,
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
      },
    );
    final envelope = response.data as Map<String, dynamic>;
    return LeaveRequestModel.fromJson(envelope['data'] as Map<String, dynamic>);
  }

  Future<void> cancelLeave({required String uuid}) async {
    await _dioClient.delete('${ApiEndpoints.leaves}/$uuid');
  }

  Future<LeaveBalanceModel> getLeaveBalances() async {
    final response = await _dioClient.get(ApiEndpoints.leaveBalances);
    final envelope = response.data as Map<String, dynamic>;
    return LeaveBalanceModel.fromJson(envelope['data'] as Map<String, dynamic>);
  }

  Future<List<LeaveTypeModel>> getLeaveTypes() async {
    final response = await _dioClient.get(ApiEndpoints.leaveTypes);
    final envelope = response.data as Map<String, dynamic>;
    final list = envelope['data'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LeaveTypeModel.fromJson)
        .toList();
  }
}
