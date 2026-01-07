import 'package:flutter/material.dart';
import 'package:project/core/constants/sizes.dart';
import 'package:project/core/constants/app_strings.dart';
import 'package:project/core/constants/colors.dart';
import 'package:project/data/repositories/formula_repository.dart';
import 'package:project/presentation/widgets/offline_badge.dart';
import 'package:project/presentation/screens/home/category_screen.dart';
import 'package:project/presentation/screens/history/favorites_screen.dart';
import 'package:project/presentation/screens/settings/settings_screen.dart';
import 'package:project/config/dependencies.dart';
import 'package:project/data/models/formula_result.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late FormulaRepository _formulaRepository;
  List<FormulaResult> _favorites = [];

  @override
  void initState() {
    super.initState();
    _formulaRepository = getIt<FormulaRepository>();
    _initializeData();
  }

  Future<void> _initializeData() async {
    // Initialize formula repository
    await _formulaRepository.loadFormulas();
    _loadFavorites();
  }

  void _loadFavorites() {
    setState(() {
      _favorites = _formulaRepository
          .getAllFormulas()
          .where((f) => f.isFavorite)
          .toList();
    });
  }

  void _toggleFavorite(FormulaResult formula) {
    // Toggle favorite status
    _formulaRepository.toggleFavorite(formula.id).then((_) {
      _loadFavorites();
    });
  }

  void _onTabChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Reload favorites when switching to favorites tab
    if (index == 1) {
      _loadFavorites();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _formulaRepository.getCategories();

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
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Home Tab
          _buildHomeTab(context, _formulaRepository, categories),
          // Favorites Tab
          FavoritesScreen(
            favorites: _favorites,
            onFormulaRemoved: (formula) {
              _toggleFavorite(formula);
            },
            onFormulaTap: (formula) {
              Navigator.pushNamed(
                context,
                '/formula-detail',
                arguments: formula,
              );
            },
          ),
          // Settings Tab
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTabChanged,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Favorites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/scanner'),
        child: const Icon(Icons.camera_alt),
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context,
      FormulaRepository formulaRepository, List<String> categories) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.paddingBase),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.browseFormulas,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSizes.paddingLarge),
          ...categories.map((category) => Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.paddingBase),
                child: _CategoryCard(
                  category: category,
                  formulaCount:
                      formulaRepository.getFormulaCountByCategory(category),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryScreen(
                        category: category,
                        formulaRepository: formulaRepository,
                      ),
                    ),
                  ),
                ),
              )),
        ],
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
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.paddingLarge,
          horizontal: AppSizes.paddingBase,
        ),
        decoration: BoxDecoration(
          color: _getCategoryColor().withOpacity(0.1),
          border: Border.all(color: _getCategoryColor(), width: 1.5),
          borderRadius: BorderRadius.circular(AppSizes.radiusBase),
        ),
        child: Row(
          children: [
            Icon(
              _getCategoryIcon(),
              size: 48,
              color: _getCategoryColor(),
            ),
            const SizedBox(width: AppSizes.paddingLarge),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _getCategoryColor(),
                    ),
                  ),
                  const SizedBox(height: AppSizes.paddingSmall),
                  Text(
                    '$formulaCount formulas',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: _getCategoryColor(),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
