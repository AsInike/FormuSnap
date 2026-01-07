import 'package:flutter/material.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/app_strings.dart';
import 'package:project/core/constants/colors.dart';
import 'package:project/data/repositories/formula_repository.dart';
import 'package:project/presentation/widgets/offline_badge.dart';
import 'package:project/presentation/widgets/custom_button.dart';

class HomeScreen extends StatelessWidget {
  final FormulaRepository formulaRepository;
  final VoidCallback onScanPressed;

  const HomeScreen({
    super.key,
    required this.formulaRepository,
    required this.onScanPressed,
  });

  @override
  Widget build(BuildContext context) {
    final categories = formulaRepository.getCategories();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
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
            // Scan Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: CustomButton(
                label: AppStrings.scanFormula,
                onPressed: onScanPressed,
                icon: Icons.camera_alt,
              ),
            ),
            const SizedBox(height: AppSizes.paddingXLarge),

            // Browse Section
            Text(
              AppStrings.browseFormulas,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSizes.paddingLarge),

            // Categories Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSizes.paddingBase,
                crossAxisSpacing: AppSizes.paddingBase,
                childAspectRatio: 1.2,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) => _CategoryCard(
                category: categories[index],
                formulaCount:
                    formulaRepository.getFormulaCountByCategory(categories[index]),
                onTap: () => Navigator.pushNamed(
                  context,
                  '/category',
                  arguments: categories[index],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final String category;
  final int formulaCount;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.formulaCount,
    required this.onTap,
  });

  Color _getCategoryColor() {
    switch (category.toLowerCase()) {
      case 'math':
        return AppColors.mathColor;
      case 'physics':
        return AppColors.physicsColor;
      case 'biology':
        return AppColors.biologyColor;
      default:
        return AppColors.primaryColor;
    }
  }

  IconData _getCategoryIcon() {
    switch (category.toLowerCase()) {
      case 'math':
        return Icons.functions;
      case 'physics':
        return Icons.science;
      case 'biology':
        return Icons.nature;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _getCategoryColor().withOpacity(0.1),
          border: Border.all(color: _getCategoryColor(), width: 1.5),
          borderRadius: BorderRadius.circular(AppSizes.radiusBase),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getCategoryIcon(),
              size: 48,
              color: _getCategoryColor(),
            ),
            const SizedBox(height: AppSizes.paddingMedium),
            Text(
              category,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _getCategoryColor(),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            Text(
              '$formulaCount formulas',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
