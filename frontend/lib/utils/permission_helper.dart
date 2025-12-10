import 'package:permission_handler/permission_handler.dart' as handler;

class PermissionHelper {
  // Request camera permission
  static Future<bool> requestCameraPermission() async {
    final status = await handler.Permission.camera.request();
    return status.isGranted;
  }

  // Check camera permission
  static Future<bool> checkCameraPermission() async {
    final status = await handler.Permission.camera.status;
    return status.isGranted;
  }

  // Request storage permission (for Android)
  static Future<bool> requestStoragePermission() async {
    if (await handler.Permission.storage.isGranted) {
      return true;
    }
    final status = await handler.Permission.storage.request();
    return status.isGranted;
  }

  // Request photos permission (for iOS and Android 13+)
  static Future<bool> requestPhotosPermission() async {
    final status = await handler.Permission.photos.request();
    return status.isGranted;
  }

  // Request all media permissions
  static Future<Map<String, bool>> requestAllMediaPermissions() async {
    final camera = await requestCameraPermission();
    final photos = await requestPhotosPermission();
    final storage = await requestStoragePermission();

    return {
      'camera': camera,
      'photos': photos,
      'storage': storage,
    };
  }

  // Open app settings
  static Future<bool> openAppSettings() async {
    return await handler.openAppSettings();
  }
}
