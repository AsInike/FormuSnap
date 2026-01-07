import 'dart:io';
import 'package:image/image.dart' as img;
import 'logger.dart';

class ImagePreprocessor {
  /// Preprocesses an image for better OCR results
  static Future<File?> preprocessImage(File imageFile) async {
    try {
      AppLogger.info('Starting image preprocessing');

      // Read the image file
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        AppLogger.error('Failed to decode image');
        return null;
      }

      // Resize if too large
      if (image.width > 2000 || image.height > 2000) {
        image = img.copyResize(image, width: 1500, height: 1500);
        AppLogger.info('Image resized');
      }

      // Convert to grayscale
      image = img.grayscale(image);
      AppLogger.info('Image converted to grayscale');

      // Enhance contrast
      image = _enhanceContrast(image);
      AppLogger.info('Contrast enhanced');

      // Save preprocessed image
      final processedBytes = img.encodeJpg(image);
      final processedFile =
          File('${imageFile.parent.path}/preprocessed_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await processedFile.writeAsBytes(processedBytes);

      AppLogger.info('Image preprocessing completed');
      return processedFile;
    } catch (e) {
      AppLogger.error('Error during image preprocessing', e);
      return null;
    }
  }

  /// Enhances contrast of the image
  static img.Image _enhanceContrast(img.Image image) {
    int minPixel = 255;
    int maxPixel = 0;

    // Find min and max pixel values
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = img.getLuminance(pixel).toInt();
        if (gray < minPixel) minPixel = gray;
        if (gray > maxPixel) maxPixel = gray;
      }
    }

    // Normalize pixel values
    final range = maxPixel - minPixel;
    if (range == 0) return image;

   for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final gray = img.getLuminance(pixel).toInt();
        final normalized = ((gray - minPixel) * 255 ~/ range).clamp(0, 255);
        image.setPixel(x, y, img.ColorRgb8(normalized, normalized, normalized));
      }
    }

    return image;
  }

  /// Rotates an image
  static Future<File?> rotateImage(File imageFile, int angle) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) return null;

      image = img.copyRotate(image, angle: angle);
      final rotatedBytes = img.encodeJpg(image);
      final rotatedFile =
          File('${imageFile.parent.path}/rotated_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await rotatedFile.writeAsBytes(rotatedBytes);

      return rotatedFile;
    } catch (e) {
      AppLogger.error('Error rotating image', e);
      return null;
    }
  }
}
