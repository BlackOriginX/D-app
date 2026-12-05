import 'dart:io';

import 'package:geolocator/geolocator.dart';

/// Where raw positions come from during a ride. The controller only knows this
/// interface, so GPS and the debug simulation are interchangeable.
abstract class RideTrackingRepository {
  /// Raw positions. Must be a fresh stream per call; cancelling the
  /// subscription must release every resource (GPS, timers).
  Stream<Position> positions();

  bool get isSimulated;
}

/// Real GPS through geolocator.
///
/// Android: the process is kept alive by the existing foreground service
/// (RideAlertService), so no second notification is configured here.
/// iOS: background updates need UIBackgroundModes = location in Info.plist.
class GpsTrackingRepository implements RideTrackingRepository {
  const GpsTrackingRepository();

  @override
  bool get isSimulated => false;

  @override
  Stream<Position> positions() {
    final LocationSettings settings;
    if (Platform.isIOS) {
      settings = AppleSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        activityType: ActivityType.automotiveNavigation,
        distanceFilter: 5,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
        allowBackgroundLocationUpdates: true,
      );
    } else {
      settings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
        intervalDuration: const Duration(seconds: 2),
      );
    }
    return Geolocator.getPositionStream(locationSettings: settings);
  }
}
