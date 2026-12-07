import 'package:permission_handler/permission_handler.dart' as permission_handler;

import 'package:volt/features/onboarding/domain/repositories/location_permission_gateway.dart';

/// Native OS permission adapter for the mandatory S-08 location setup.
///
/// Sequence:
/// 1. Request foreground location (When In Use) if it is not already granted.
/// 2. Request Always/background location in the same S-08 journey.
/// 3. On Android 11+, the OS may require the user to enable "Allow all the
///    time" from the app's Location Settings page. The app re-checks status
///    when the user returns to VOLT.
///
/// This adapter is not called from S-09 or from later active-trip screens.
class PermissionHandlerLocationPermissionGateway
    implements LocationPermissionGateway {
  @override
  Future<LocationPermissionResult> checkRequiredLocationAccess() async {
    final permission_handler.PermissionStatus foreground =
        await permission_handler.Permission.locationWhenInUse.status;
    final permission_handler.PermissionStatus background =
        await permission_handler.Permission.locationAlways.status;
    return _mapStatuses(foreground: foreground, background: background);
  }

  @override
  Future<LocationPermissionResult> requestRequiredLocationAccess() async {
    permission_handler.PermissionStatus foreground =
        await permission_handler.Permission.locationWhenInUse.status;

    if (foreground.isPermanentlyDenied || foreground.isRestricted) {
      final permission_handler.PermissionStatus background =
          await permission_handler.Permission.locationAlways.status;
      return _mapStatuses(
        foreground: foreground,
        background: background,
      );
    }

    if (!foreground.isGranted) {
      foreground =
          await permission_handler.Permission.locationWhenInUse.request();
      if (!foreground.isGranted) {
        final permission_handler.PermissionStatus background =
            await permission_handler.Permission.locationAlways.status;
        return _mapStatuses(
          foreground: foreground,
          background: background,
        );
      }
    }

    permission_handler.PermissionStatus background =
        await permission_handler.Permission.locationAlways.status;
    if (background.isPermanentlyDenied || background.isRestricted) {
      foreground =
          await permission_handler.Permission.locationWhenInUse.status;
      return _mapStatuses(
        foreground: foreground,
        background: background,
      );
    }
    if (!background.isGranted) {
      // Android 10 and lower may present an OS permission choice here.
      // Android 11+ requires the user to enable "Allow all the time" in
      // application Location Settings. iOS may stage the Always upgrade
      // prompt after When In Use was granted. All steps stay inside S-08.
      background =
          await permission_handler.Permission.locationAlways.request();
    }

    // Re-read both levels because Android may return from Settings after the
    // locationAlways request has opened the native application permission UI.
    foreground =
        await permission_handler.Permission.locationWhenInUse.status;
    background = await permission_handler.Permission.locationAlways.status;

    return _mapStatuses(foreground: foreground, background: background);
  }

  @override
  Future<bool> openAppSettings() => permission_handler.openAppSettings();

  LocationPermissionResult _mapStatuses({
    required permission_handler.PermissionStatus foreground,
    required permission_handler.PermissionStatus background,
  }) {
    if (foreground.isRestricted || background.isRestricted) {
      return LocationPermissionResult.restricted;
    }

    if (foreground.isPermanentlyDenied || background.isPermanentlyDenied) {
      return LocationPermissionResult.permanentlyDenied;
    }

    if (!foreground.isGranted) {
      return LocationPermissionResult.denied;
    }

    if (!background.isGranted) {
      return LocationPermissionResult.backgroundAccessRequired;
    }

    return LocationPermissionResult.granted;
  }
}
