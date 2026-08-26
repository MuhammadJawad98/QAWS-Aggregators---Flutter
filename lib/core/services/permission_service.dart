import 'package:permission_handler/permission_handler.dart';

enum AppPermissionResult { granted, denied, permanentlyDenied }

class PermissionService {
  const PermissionService();

  Future<AppPermissionResult> requestCamera() {
    return _request(Permission.camera);
  }

  Future<AppPermissionResult> requestGallery() {
    return _request(Permission.photos);
  }

  Future<AppPermissionResult> _request(Permission permission) async {
    final status = await permission.request();
    if (status.isGranted || status.isLimited) {
      return AppPermissionResult.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return AppPermissionResult.permanentlyDenied;
    }
    return AppPermissionResult.denied;
  }

  Future<bool> openSettings() => openAppSettings();
}
