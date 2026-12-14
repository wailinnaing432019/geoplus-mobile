import 'package:dio/dio.dart';
import '../error/failures.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
    this.details,
  });

  final String message;
  final int? statusCode;
  final String? errorCode;
  final Map<String, dynamic>? details;

  factory ApiException.fromDioException(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const ApiException(
        message: 'Unable to reach server. Please check your internet connection.',
        errorCode: 'NETWORK_ERROR',
      );
    }

    final response = error.response;
    final statusCode = response?.statusCode;
    final body = response?.data;

    String message = statusCode == 413
        ? 'Uploaded image is too large for the server (HTTP 413).'
        : (statusCode == 502 || statusCode == 503 || statusCode == 504)
            ? 'Server is temporarily unavailable (HTTP $statusCode). Please try again.'
            : statusCode != null
                ? 'An unexpected server error occurred (HTTP $statusCode).'
                : 'An unexpected server error occurred.';
    String? errorCode = statusCode == 413 ? 'PAYLOAD_TOO_LARGE' : null;
    Map<String, dynamic>? details;

    if (body is Map<String, dynamic>) {
      if (body['message'] is String && (body['message'] as String).isNotEmpty) {
        message = body['message'] as String;
      }

      final errors = body['errors'];
      if (errors is Map<String, dynamic>) {
        details = errors;
        if (errors['code'] is String) {
          errorCode = errors['code'] as String;
        } else {
          // Laravel validation errors: extract first field error message
          for (final entry in errors.values) {
            if (entry is List && entry.isNotEmpty && entry.first is String) {
              message = entry.first as String;
              break;
            }
          }
        }
      }
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      errorCode: errorCode,
      details: details,
    );
  }

  Failure toFailure() {
    if (errorCode == 'NETWORK_ERROR') {
      return NetworkFailure(message, code: errorCode);
    }
    if (errorCode == 'DEVICE_ALREADY_BOUND_TO_ANOTHER_USER') {
      return DeviceAlreadyBoundFailure(message);
    }
    if (errorCode == 'ACCOUNT_BOUND_TO_ANOTHER_DEVICE') {
      return AccountBoundToAnotherDeviceFailure(message);
    }
    if (errorCode == 'DEVICE_MISMATCH') {
      return DeviceMismatchFailure(message);
    }
    if (errorCode == 'SUBSCRIPTION_EXPIRED') {
      return SubscriptionExpiredFailure(message);
    }
    if (errorCode == 'FAKE_GPS_DETECTED') {
      return FakeGpsFailure(message);
    }
    if (errorCode == 'OUTSIDE_GEOFENCE') {
      return OutsideGeofenceFailure(
        message,
        distanceMeters: (details?['distance_meters'] as num?)?.toDouble(),
        allowedRadiusMeters: (details?['allowed_radius_meters'] as num?)?.toInt(),
      );
    }
    if (statusCode == 401) {
      return UnauthorizedFailure(message, code: errorCode);
    }
    if (statusCode == 422) {
      return ValidationFailure(message, code: errorCode);
    }
    return ServerFailure(message, code: errorCode);
  }

  @override
  String toString() => 'ApiException($statusCode, $errorCode): $message';
}
