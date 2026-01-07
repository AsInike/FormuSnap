import 'package:flutter/material.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/app_strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        children: [
          // Offline Mode Section
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.offlineMode,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSizes.paddingMedium),
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingBase),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    border: Border.all(color: Colors.black),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: AppSizes.paddingMedium),
                      Expanded(
                        child: Text(
                          AppStrings.offlineModeEnabled,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 32),

          // About Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.aboutApp,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSizes.paddingLarge),
                ListTile(
                  title: const Text(AppStrings.appVersion_label),
                  subtitle: const Text(AppStrings.appVersion),
                ),
              ],
            ),
          ),

          const Divider(height: 32),

          // Information
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Information',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSizes.paddingLarge),
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('How to Use'),
                  onTap: () => _showHowToUse(context),
                ),
                ListTile(
                  leading: const Icon(Icons.help),
                  title: const Text('FAQ'),
                  onTap: () => _showFAQ(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showHowToUse(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('How to Use'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('1. Browse Formulas: Navigate through Math, Physics, and Biology categories.\n\n'
                  '2. Search: Use the search bar to find specific formulas.\n\n'
                  '3. Scan: Open the scanner to extract formulas from images.\n\n'
                  '4. Favorites: Save your favorite formulas for quick access.\n\n'
                  '5. History: View your recent scans and searches.\n\n'
                  'All features work completely offline!'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showFAQ(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('FAQ'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Q: Do I need internet?\n'
                  'A: No! This app works 100% offline.\n\n'
                  'Q: How accurate is the OCR?\n'
                  'A: OCR accuracy depends on image quality. Use clear, well-lit photos.\n\n'
                  'Q: Can I edit formulas?\n'
                  'A: You can view extracted text and correct it manually.\n\n'
                  'Q: Where is my data stored?\n'
                  'A: All data is stored locally on your device.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
