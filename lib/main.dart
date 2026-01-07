import 'package:flutter/material.dart';
import 'package:project/config/dependencies.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/presentation/themes/app_theme.dart';
import 'package:project/core/constants/app_strings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const OfflineFormulaApp());
}

class OfflineFormulaApp extends StatelessWidget {
  const OfflineFormulaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      initialRoute: AppRoutes.welcome,
      debugShowCheckedModeBanner: false,
    );
  }
}

