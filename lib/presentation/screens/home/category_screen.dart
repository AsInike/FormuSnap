import 'package:flutter/material.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/app_strings.dart';
import 'package:project/data/repositories/formula_repository.dart';
import 'package:project/data/models/formula_result.dart';
import 'package:project/presentation/widgets/offline_badge.dart';

class CategoryScreen extends StatefulWidget {
  final String category;
  final FormulaRepository formulaRepository;

  const CategoryScreen({
    super.key,
    required this.category,
    required this.formulaRepository,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<FormulaResult> _filteredFormulas;

  @override
  void initState() {
    super.initState();
    _updateFilteredFormulas();
  }

  void _updateFilteredFormulas() {
    final allFormulas =
        widget.formulaRepository.getFormulasByCategory(widget.category);

    if (_searchController.text.isEmpty) {
      _filteredFormulas = allFormulas;
    } else {
      _filteredFormulas = allFormulas
          .where((formula) =>
              formula.name
                  .toLowerCase()
                  .contains(_searchController.text.toLowerCase()) ||
              formula.formula
                  .toLowerCase()
                  .contains(_searchController.text.toLowerCase()))
          .toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        actions: const [
          Padding(
            padding: EdgeInsets.all(AppSizes.paddingBase),
            child: OfflineBadge(isOnline: false),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingBase),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppStrings.searchFormulas,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _updateFilteredFormulas();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusMedium),
                ),
              ),
              onChanged: (_) => _updateFilteredFormulas(),
            ),
          ),

          // Formula List
          Expanded(
            child: _filteredFormulas.isEmpty
                ? Center(
                    child: Text(
                      _searchController.text.isEmpty
                          ? 'No formulas found'
                          : AppStrings.noResultsFound,
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredFormulas.length,
                    itemBuilder: (context, index) {
                      final formula = _filteredFormulas[index];
                      return _FormulaListItem(
                        formula: formula,
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/formula-detail',
                          arguments: formula,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _FormulaListItem extends StatelessWidget {
  final FormulaResult formula;
  final VoidCallback onTap;

  const _FormulaListItem({
    required this.formula,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(formula.name),
      subtitle: Text(
        formula.formula,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.arrow_forward_ios),
    );
  }
}
