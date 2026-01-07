import 'dart:io';
import 'package:project/core/services/ocr_service.dart';
import 'package:project/core/services/formula_detector.dart';
import 'package:project/core/services/local_storage_service.dart';
import 'package:project/core/utils/image_preprocessor.dart';
import 'package:project/core/utils/logger.dart';
import 'package:project/data/models/formula_result.dart';

class OCRRepository {
  final OCRService _ocrService;
  final FormulaDetector _formulaDetector;

  OCRRepository({
    required OCRService ocrService,
    required FormulaDetector formulaDetector,
    required LocalStorageService storageService,
  })  : _ocrService = ocrService,
        _formulaDetector = formulaDetector;

  /// Processes an image and returns matching formulas
  Future<List<FormulaResult>> processImage(
    File imageFile,
    List<FormulaResult> availableFormulas,
  ) async {
    try {
      AppLogger.info('Processing image in OCR repository');

      // Preprocess image
      final preprocessedImage = await ImagePreprocessor.preprocessImage(imageFile);
      if (preprocessedImage == null) {
        AppLogger.warning('Image preprocessing failed');
        return [];
      }

      // Extract text using OCR
      final extractedText = await _ocrService.extractTextFromImage(preprocessedImage);

      if (extractedText.isEmpty) {
        AppLogger.warning('No text extracted from image');
        return [];
      }

      // Detect formulas
      final matchedFormulas = _formulaDetector.detectFormulas(
        extractedText,
        availableFormulas,
      );

      AppLogger.info('Matched ${matchedFormulas.length} formulas');

      return matchedFormulas;
    } catch (e) {
      AppLogger.error('Error processing image in OCR repository', e);
      return [];
    }
  }

  /// Gets best matching formula
  Future<FormulaResult?> procesImageGetBest(
    File imageFile,
    List<FormulaResult> availableFormulas,
  ) async {
    try {
      final matches = await processImage(imageFile, availableFormulas);
      return matches.isNotEmpty ? matches.first : null;
    } catch (e) {
      AppLogger.error('Error getting best formula match', e);
      return null;
    }
  }

  /// Extracts text from image without formula matching
  Future<String> extractTextOnly(File imageFile) async {
    try {
      AppLogger.info('Extracting text only');

      final preprocessedImage = await ImagePreprocessor.preprocessImage(imageFile);
      if (preprocessedImage == null) {
        return '';
      }

      return await _ocrService.extractTextFromImage(preprocessedImage);
    } catch (e) {
      AppLogger.error('Error extracting text', e);
      return '';
    }
  }

  /// Processes multiple images
  Future<List<FormulaResult>> processMultipleImages(
    List<File> imageFiles,
    List<FormulaResult> availableFormulas,
  ) async {
    try {
      final allMatches = <FormulaResult>[];

      for (final imageFile in imageFiles) {
        final matches = await processImage(imageFile, availableFormulas);
        allMatches.addAll(matches);
      }

      // Remove duplicates
      final uniqueMatches = <String, FormulaResult>{};
      for (final match in allMatches) {
        uniqueMatches[match.id] = match;
      }

      return uniqueMatches.values.toList();
    } catch (e) {
      AppLogger.error('Error processing multiple images', e);
      return [];
    }
  }

  /// Disposes OCR resources
  Future<void> dispose() async {
    try {
      await _ocrService.dispose();
      AppLogger.info('OCR Repository disposed');
    } catch (e) {
      AppLogger.error('Error disposing OCR Repository', e);
    }
  }
}
