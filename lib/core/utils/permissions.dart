import 'package:permission_handler/permission_handler.dart';
import 'logger.dart';

class PermissionHelper {
  static Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      AppLogger.info('Camera permission status: $status');
      return status.isGranted;
    } catch (e) {
      AppLogger.error('Error requesting camera permission', e);
      return false;
    }
  }

  static Future<bool> requestGalleryPermission() async {
    try {
      final status = await Permission.photos.request();
      AppLogger.info('Gallery permission status: $status');
      return status.isGranted;
    } catch (e) {
      AppLogger.error('Error requesting gallery permission', e);
      return false;
    }
  }

  static Future<bool> requestStoragePermission() async {
    try {
      final status = await Permission.storage.request();
      AppLogger.info('Storage permission status: $status');
      return status.isGranted;
    } catch (e) {
      AppLogger.error('Error requesting storage permission', e);
      return false;
    }
  }

  static Future<bool> hasCameraPermission() async {
    final status = await Permission.camera.status;
    return status.isGranted;
  }

  static Future<bool> hasGalleryPermission() async {
    final status = await Permission.photos.status;
    return status.isGranted;
  }

  static Future<bool> hasStoragePermission() async {
    final status = await Permission.storage.status;
    return status.isGranted;
  }
}
