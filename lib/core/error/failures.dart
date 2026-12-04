sealed class Failure {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message, {super.code});
}

final class DeviceAlreadyBoundFailure extends Failure {
  const DeviceAlreadyBoundFailure(super.message)
      : super(code: 'DEVICE_ALREADY_BOUND_TO_ANOTHER_USER');
}

final class AccountBoundToAnotherDeviceFailure extends Failure {
  const AccountBoundToAnotherDeviceFailure(super.message)
      : super(code: 'ACCOUNT_BOUND_TO_ANOTHER_DEVICE');
}

final class DeviceMismatchFailure extends Failure {
  const DeviceMismatchFailure(super.message) : super(code: 'DEVICE_MISMATCH');
}

final class SubscriptionExpiredFailure extends Failure {
  const SubscriptionExpiredFailure(super.message)
      : super(code: 'SUBSCRIPTION_EXPIRED');
}

final class FakeGpsFailure extends Failure {
  const FakeGpsFailure(super.message) : super(code: 'FAKE_GPS_DETECTED');
}

final class OutsideGeofenceFailure extends Failure {
  const OutsideGeofenceFailure(
    super.message, {
    this.distanceMeters,
    this.allowedRadiusMeters,
  }) : super(code: 'OUTSIDE_GEOFENCE');

  final double? distanceMeters;
  final int? allowedRadiusMeters;
}

final class LocationFailure extends Failure {
  const LocationFailure(super.message, {super.code});
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}
