import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/app_strings.dart';
import 'package:project/data/models/formula_result.dart';
import 'package:project/data/repositories/formula_repository.dart';
import 'package:project/presentation/widgets/offline_badge.dart';
import 'package:project/presentation/widgets/custom_button.dart';
import 'package:project/config/dependencies.dart';

class FormulaDetailScreen extends StatefulWidget {
  final FormulaResult formula;

  const FormulaDetailScreen({
    super.key,
    required this.formula,
  });

  @override
  State<FormulaDetailScreen> createState() => _FormulaDetailScreenState();
}

class _FormulaDetailScreenState extends State<FormulaDetailScreen> {
  final FormulaRepository _formulaRepository = getIt<FormulaRepository>();

  void _toggleFavorite() async {
    await _formulaRepository.toggleFavorite(widget.formula.id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.resultTitle),
        actions: [
          IconButton(
            icon: Icon(
              widget.formula.isFavorite ? Icons.bookmark : Icons.bookmark_border,
              color: widget.formula.isFavorite ? Colors.yellow : null,
            ),
            onPressed: _toggleFavorite,
          ),
          const Padding(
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
            // Category Badge
            CategoryBadge(category: widget.formula.category),
            const SizedBox(height: AppSizes.paddingLarge),

            // Formula Name
            Text(
              widget.formula.name,
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: AppSizes.paddingLarge),

            // Formula/Equation Section
            _Section(
              title: AppStrings.equation,
              content: widget.formula.formula,
            ),
            const SizedBox(height: AppSizes.paddingXLarge),

            // Description Section
            _Section(
              title: AppStrings.description,
              content: widget.formula.description,
            ),
            const SizedBox(height: AppSizes.paddingXLarge),

            // Example Section
            _Section(
              title: AppStrings.example,
              content: widget.formula.example,
            ),
            const SizedBox(height: AppSizes.paddingXLarge),

            // Copy Button
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                label: AppStrings.copyFormula,
                onPressed: () => _copyToClipboard(context, widget.formula.formula),
                isPrimary: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.copied)),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String content;

  const _Section({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSizes.paddingMedium),
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingBase),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey[800]
                : Colors.grey[100],
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
          child: Text(
            content,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    );
  }
}
