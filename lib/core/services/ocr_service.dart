import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../utils/logger.dart';
import '../utils/math_cleaner.dart';

class OCRService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  /// Extracts text from an image file
  Future<String> extractTextFromImage(File imageFile) async {
    try {
      AppLogger.info('Starting text extraction from image: ${imageFile.path}');

      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      var extractedText = '';
      for (TextBlock block in recognizedText.blocks) {
        extractedText += '${block.text} ';
      }

      AppLogger.info('Text extracted: $extractedText');

      // Clean the extracted text
      final cleanedText = MathCleaner.cleanMathText(extractedText);

      return cleanedText;
    } catch (e) {
      AppLogger.error('Error extracting text from image', e);
      return '';
    }
  }

  /// Extracts text from multiple images
  Future<List<String>> extractTextFromImages(List<File> imageFiles) async {
    final results = <String>[];
    for (final imageFile in imageFiles) {
      final text = await extractTextFromImage(imageFile);
      results.add(text);
    }
    return results;
  }

  /// Closes the text recognizer
  Future<void> dispose() async {
    try {
      await _textRecognizer.close();
      AppLogger.info('OCR Service disposed');
    } catch (e) {
      AppLogger.error('Error disposing OCR Service', e);
    }
  }
}
