import 'package:geolocator/geolocator.dart';
import '../error/failures.dart';

class SecureLocationReading {
  const SecureLocationReading({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.isMocked,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final bool isMocked;
}

enum LocationSecurityIssue {
  gpsDisabled,
  permissionDenied,
  permissionDeniedForever,
  fakeGpsDetected,
}

class LocationSecurityException implements Exception {
  const LocationSecurityException(
    this.message, {
    this.isMocked = false,
    this.issue,
  });

  final String message;
  final bool isMocked;
  final LocationSecurityIssue? issue;

  Failure toFailure() {
    if (isMocked) {
      return FakeGpsFailure(message);
    }
    return LocationFailure(message);
  }
}

class LocationSecurityService {
  /// Fetch the current GPS reading and flag mock/fake GPS locations.
  Future<SecureLocationReading> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationSecurityException(
        'Location services (GPS) are disabled. Please enable GPS to continue.',
        issue: LocationSecurityIssue.gpsDisabled,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationSecurityException(
        'Location permission was denied. Please grant location access.',
        issue: LocationSecurityIssue.permissionDenied,
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationSecurityException(
        'Location permission is permanently denied. Enable it in device settings.',
        issue: LocationSecurityIssue.permissionDeniedForever,
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );

    return SecureLocationReading(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      isMocked: position.isMocked,
    );
  }

  /// Ensures GPS is genuine before executing a check-in or check-out call.
  Future<SecureLocationReading> getVerifiedLocationOrThrow() async {
    final reading = await getCurrentLocation();
    if (reading.isMocked) {
      throw const LocationSecurityException(
        'Fake GPS / Mock Location detected. Disable mock location apps to check in.',
        isMocked: true,
        issue: LocationSecurityIssue.fakeGpsDetected,
      );
    }
    return reading;
  }

  /// Calculate Haversine distance in meters between two coordinate pairs.
  double calculateDistanceMeters({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }
}
