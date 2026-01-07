import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../utils/logger.dart';
import '../utils/permissions.dart';

class CameraService {
  final ImagePicker _imagePicker = ImagePicker();

  /// Captures a photo using the camera
  Future<File?> capturePhoto() async {
    try {
      final hasCameraPermission = await PermissionHelper.requestCameraPermission();

      if (!hasCameraPermission) {
        AppLogger.warning('Camera permission denied');
        return null;
      }

      AppLogger.info('Opening camera');

      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo != null) {
        AppLogger.info('Photo captured: ${photo.path}');
        return File(photo.path);
      }

      return null;
    } catch (e) {
      AppLogger.error('Error capturing photo', e);
      return null;
    }
  }

  /// Picks an image from the gallery
  Future<File?> pickImageFromGallery() async {
    try {
      final hasGalleryPermission = await PermissionHelper.requestGalleryPermission();

      if (!hasGalleryPermission) {
        AppLogger.warning('Gallery permission denied');
        return null;
      }

      AppLogger.info('Opening gallery');

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        AppLogger.info('Image selected: ${image.path}');
        return File(image.path);
      }

      return null;
    } catch (e) {
      AppLogger.error('Error picking image from gallery', e);
      return null;
    }
  }

  /// Picks multiple images from the gallery
  Future<List<File>> pickMultipleImages() async {
    try {
      final hasGalleryPermission = await PermissionHelper.requestGalleryPermission();

      if (!hasGalleryPermission) {
        AppLogger.warning('Gallery permission denied');
        return [];
      }

      AppLogger.info('Opening gallery for multiple selection');

      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 85,
      );

      final files = images.map((image) => File(image.path)).toList();
      AppLogger.info('Selected ${files.length} images');

      return files;
    } catch (e) {
      AppLogger.error('Error picking multiple images', e);
      return [];
    }
  }

  /// Checks if camera is available
  Future<bool> isCameraAvailable() async {
    try {
      return await PermissionHelper.hasCameraPermission();
    } catch (e) {
      AppLogger.error('Error checking camera availability', e);
      return false;
    }
  }
}
