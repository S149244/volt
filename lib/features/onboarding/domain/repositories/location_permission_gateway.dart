enum LocationPermissionResult {
  granted,
  denied,
  backgroundAccessRequired,
  permanentlyDenied,
  restricted,
}

/// Adapter around the native foreground + Always/background location flow.
/// The app requests both permission levels during S-08 only. Later screens
/// check the resulting OS state but never initiate another permission request.
abstract class LocationPermissionGateway {
  Future<LocationPermissionResult> checkRequiredLocationAccess();

  Future<LocationPermissionResult> requestRequiredLocationAccess();

  Future<bool> openAppSettings();
}
