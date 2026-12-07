import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:volt/features/onboarding/domain/repositories/onboarding_permission_gateway.dart';

/// Native permission requests used by S-09.
///
/// Calls are exposed one at a time. The S-09 Bloc awaits Camera, Photos/Files
/// and Notifications in sequence and records each result. A denial is a normal
/// result and never prevents the following category from being requested.
class PermissionHandlerOnboardingPermissionGateway
    implements OnboardingPermissionGateway {
  const PermissionHandlerOnboardingPermissionGateway();

  @override
  Future<String> requestCamera() => _request(Permission.camera);

  @override
  Future<String> requestPhotosFiles() async {
    try {
      final PermissionStatus photos = await Permission.photos.request();

      // Permission.photos maps to READ_MEDIA_IMAGES on Android 13+. On older
      // Android versions the legacy external-storage permission is used.
      // Android 13+ ignores that legacy permission, so this fallback does not
      // create another prompt on those versions.
      if (defaultTargetPlatform == TargetPlatform.android && photos.isDenied) {
        final PermissionStatus legacyStorage =
            await Permission.storage.request();
        if (!legacyStorage.isDenied) {
          return _statusName(legacyStorage);
        }
      }

      return _statusName(photos);
    } catch (_) {
      return 'error';
    }
  }

  @override
  Future<String> requestNotifications() => _request(Permission.notification);

  Future<String> _request(Permission permission) async {
    try {
      final status = await permission.request();
      return _statusName(status);
    } catch (_) {
      return 'error';
    }
  }

  String _statusName(PermissionStatus status) {
    if (status.isLimited) return 'limited';
    if (status.isProvisional) return 'provisional';
    if (status.isGranted) return 'granted';
    if (status.isPermanentlyDenied) return 'permanentlyDenied';
    if (status.isRestricted) return 'restricted';
    return 'denied';
  }
}
