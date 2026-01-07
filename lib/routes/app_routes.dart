import 'package:flutter/material.dart';
import 'package:project/presentation/screens/welcome/welcome_screen.dart';
import 'package:project/presentation/screens/home/main_screen.dart';
import 'package:project/presentation/screens/home/category_screen.dart';
import 'package:project/presentation/screens/result/formula_detail_screen.dart';
import 'package:project/presentation/screens/camera/scanner_screen_stateful.dart';
import 'package:project/config/dependencies.dart';
import 'package:project/data/models/formula_result.dart';
import 'package:project/data/repositories/formula_repository.dart';

class AppRoutes {
  static const String welcome = '/';
  static const String home = '/home';
  static const String category = '/category';
  static const String formulaDetail = '/formula-detail';
  static const String scanner = '/scanner';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());

      case home:
        return MaterialPageRoute(builder: (_) => const MainScreen());

      case category:
        final category = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => CategoryScreen(
            category: category,
            formulaRepository: getIt<FormulaRepository>(),
          ),
        );

      case formulaDetail:
        final formula = settings.arguments as FormulaResult;
        return MaterialPageRoute(
          builder: (_) => FormulaDetailScreen(formula: formula),
        );

      case scanner:
        return MaterialPageRoute(
          builder: (_) => const ScannerScreenStateful(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Route not found')),
          ),
        );
    }
  }
}