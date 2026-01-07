import 'package:get_it/get_it.dart';
import 'package:project/core/services/ocr_service.dart';
import 'package:project/core/services/formula_detector.dart';
import 'package:project/core/services/local_storage_service.dart';
import 'package:project/core/services/camera_service.dart';
import 'package:project/data/repositories/formula_repository.dart';
import 'package:project/data/repositories/ocr_repository.dart';
import 'package:project/data/repositories/history_repository.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Services
  getIt.registerSingleton<OCRService>(OCRService());
  getIt.registerSingleton<FormulaDetector>(FormulaDetector());
  getIt.registerSingleton<CameraService>(CameraService());

  final storageService = LocalStorageService();
  await storageService.initialize();
  getIt.registerSingleton<LocalStorageService>(storageService);

  // Repositories
  getIt.registerSingleton<FormulaRepository>(
    FormulaRepository(storageService: storageService),
  );
  getIt.registerSingleton<OCRRepository>(
    OCRRepository(
      ocrService: getIt<OCRService>(),
      formulaDetector: getIt<FormulaDetector>(),
      storageService: getIt<LocalStorageService>(),
    ),
  );
  getIt.registerSingleton<HistoryRepository>(
    HistoryRepository(storageService: getIt<LocalStorageService>()),
  );

  // Initialize repositories
  await getIt<FormulaRepository>().loadFormulas();
}
