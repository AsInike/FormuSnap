import 'package:flutter/material.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/app_strings.dart';
import 'package:project/data/models/formula_result.dart';

class FavoritesScreen extends StatelessWidget {
  final List<FormulaResult> favorites;
  final Function(FormulaResult) onFormulaRemoved;
  final Function(FormulaResult) onFormulaTap;

  const FavoritesScreen({
    super.key,
    required this.favorites,
    required this.onFormulaRemoved,
    required this.onFormulaTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: AppSizes.paddingLarge),
                  Text(AppStrings.noFavoritesYet),
                ],
              ),
            )
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) => _FavoriteItemTile(
                formula: favorites[index],
                onTap: () => onFormulaTap(favorites[index]),
                onRemove: () => onFormulaRemoved(favorites[index]),
              ),
            ),
    );
  }
}

class _FavoriteItemTile extends StatelessWidget {
  final FormulaResult formula;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavoriteItemTile({
    required this.formula,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        _getCategoryIcon(),
        color: _getCategoryColor(),
      ),
      title: Text(formula.name),
      subtitle: Text(
        formula.category,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.bookmark, color: Colors.yellow),
        onPressed: onRemove,
      ),
    );
  }

  IconData _getCategoryIcon() {
    switch (formula.category.toLowerCase()) {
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

  Color _getCategoryColor() {
    switch (formula.category.toLowerCase()) {
      case 'math':
        return Colors.indigo;
      case 'physics':
        return Colors.purple;
      case 'biology':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
