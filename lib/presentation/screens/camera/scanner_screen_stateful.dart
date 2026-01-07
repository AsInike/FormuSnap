import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/app_strings.dart';
import 'package:project/presentation/widgets/offline_badge.dart';
import 'package:project/presentation/widgets/custom_button.dart';
import 'package:project/config/dependencies.dart';
import 'package:project/core/services/ocr_service.dart';
import 'package:project/data/repositories/formula_repository.dart';

class ScannerScreenStateful extends StatefulWidget {
  const ScannerScreenStateful({super.key});

  @override
  State<ScannerScreenStateful> createState() => _ScannerScreenStatefulState();
}

class _ScannerScreenStatefulState extends State<ScannerScreenStateful> {
  File? _selectedImage;
  XFile? _selectedXFile;
  bool _isProcessing = false;
  String _error = '';
  
  final ImagePicker _imagePicker = ImagePicker();
  final OCRService _ocrService = getIt<OCRService>();
  final FormulaRepository _formulaRepository = getIt<FormulaRepository>();

  Future<void> _selectFromGallery() async {
    try {
      setState(() {
        _error = '';
      });
      
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      
      if (pickedFile != null) {
        setState(() {
          _selectedXFile = pickedFile;
          if (!kIsWeb) {
            _selectedImage = File(pickedFile.path);
          }
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to select image: $e';
      });
    }
  }

  Future<void> _capturePhoto() async {
    try {
      setState(() {
        _error = '';
      });
      
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
      );
      
      if (pickedFile != null) {
        setState(() {
          _selectedXFile = pickedFile;
          if (!kIsWeb) {
            _selectedImage = File(pickedFile.path);
          }
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to capture photo: $e';
      });
    }
  }

  Future<void> _processImage() async {
    if (_selectedXFile == null) return;

    setState(() {
      _isProcessing = true;
      _error = '';
    });

    try {
      File? imageFile;
      if (kIsWeb) {
        // On web, we need to handle the file differently
        // For now, show error that OCR is not supported on web
        setState(() {
          _error = 'OCR is not supported on web. Please use mobile app.';
          _isProcessing = false;
        });
        return;
      } else {
        imageFile = _selectedImage;
      }

      if (imageFile == null) {
        setState(() {
          _error = 'No image file available';
          _isProcessing = false;
        });
        return;
      }

      // Extract text from image using OCR
      final extractedText = await _ocrService.extractTextFromImage(imageFile);
      
      if (extractedText.isEmpty) {
        setState(() {
          _error = 'No text detected in image';
          _isProcessing = false;
        });
        return;
      }

      // Search for matching formulas
      final matchedFormulas = _formulaRepository.searchFormulas(extractedText);
      
      if (matchedFormulas.isEmpty) {
        setState(() {
          _error = 'No matching formulas found';
          _isProcessing = false;
        });
        return;
      }

      // Navigate to first result
      if (mounted) {
        Navigator.pushNamed(
          context,
          '/formula-detail',
          arguments: matchedFormulas.first,
        );
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to process image: $e';
      });
    } finally{
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.scannerTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.all(AppSizes.paddingBase),
            child: OfflineBadge(isOnline: false),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingBase),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Preview
            if (_selectedXFile != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radiusBase),
                child: kIsWeb
                    ? Image.network(
                        _selectedXFile!.path,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 300,
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(Icons.error, size: 64, color: Colors.red),
                            ),
                          );
                        },
                      )
                    : Image.file(
                        _selectedImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 300,
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(Icons.error, size: 64, color: Colors.red),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: AppSizes.paddingLarge),
            ] else ...[
              Container(
                height: 300,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(AppSizes.radiusBase),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),
                      Text(
                        'No image selected',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.paddingXLarge),
            ],

            // Error Message
            if (_error.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingBase),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[700]),
                    const SizedBox(width: AppSizes.paddingSmall),
                    Expanded(
                      child: Text(
                        _error,
                        style: TextStyle(color: Colors.red[700]),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.paddingLarge),
            ],

            // Buttons
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: AppStrings.selectFromGallery,
                onPressed: _isProcessing ? () {} : _selectFromGallery,
                icon: Icons.photo_library,
              ),
            ),
            const SizedBox(height: AppSizes.paddingMedium),

            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: AppStrings.takePhoto,
                onPressed: _isProcessing ? () {} : _capturePhoto,
                icon: Icons.camera_alt,
                isPrimary: false,
              ),
            ),
            const SizedBox(height: AppSizes.paddingXLarge),

            if (_selectedXFile != null)
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  label: _isProcessing ? AppStrings.processing : 'Process Image',
                  onPressed: _isProcessing ? () {} : _processImage,
                  isLoading: _isProcessing,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
