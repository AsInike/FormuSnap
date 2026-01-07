import 'dart:io';
import 'package:flutter/material.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/app_strings.dart';
import 'package:project/presentation/widgets/offline_badge.dart';
import 'package:project/presentation/widgets/custom_button.dart';

class ScannerScreen extends StatelessWidget {
  final VoidCallback onSelectFromGallery;
  final VoidCallback onCapturePhoto;
  final VoidCallback onProcess;
  final bool isProcessing;
  final String? selectedImagePath;
  final String error;

  const ScannerScreen({
    super.key,
    required this.onSelectFromGallery,
    required this.onCapturePhoto,
    required this.onProcess,
    this.isProcessing = false,
    this.selectedImagePath,
    this.error = '',
  });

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
            if (selectedImagePath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radiusBase),
                child: Image.file(
                  File(selectedImagePath!),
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
            if (error.isNotEmpty) ...[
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
                        error,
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
                onPressed: isProcessing ? () {} : onSelectFromGallery,
                icon: Icons.photo_library,
              ),
            ),
            const SizedBox(height: AppSizes.paddingMedium),

            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: AppStrings.takePhoto,
                onPressed: isProcessing ? () {} : onCapturePhoto,
                icon: Icons.camera_alt,
                isPrimary: false,
              ),
            ),
            const SizedBox(height: AppSizes.paddingXLarge),

            if (selectedImagePath != null)
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  label: isProcessing ? AppStrings.processing : 'Process Image',
                  onPressed: isProcessing ? () {} : onProcess,
                  isLoading: isProcessing,
                ),
              ),
          ],
        ),
      ),
    );
  }
}