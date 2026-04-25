import 'package:flutter/material.dart';
import 'features/calculator/data/repositories/history_repository_impl.dart';
import 'features/calculator/domain/services/calculator_engine.dart';
import 'features/calculator/domain/usecases/history_usecases.dart';
import 'features/calculator/presentation/notifier/calculator_notifier.dart';
import 'features/calculator/presentation/pages/calculator_page.dart';

void main() {
  // 1. Initialize Services & Repositories
  final engine = CalculatorEngine();
  final historyRepository = HistoryRepositoryImpl();

  // 2. Initialize UseCases
  final saveHistoryUseCase = SaveHistoryUseCase(historyRepository);
  final getHistoryUseCase = GetHistoryUseCase(historyRepository);
  final clearHistoryUseCase = ClearHistoryUseCase(historyRepository);

  // 3. Initialize Notifier
  final notifier = CalculatorNotifier(
    engine: engine,
    saveHistoryUseCase: saveHistoryUseCase,
    getHistoryUseCase: getHistoryUseCase,
    clearHistoryUseCase: clearHistoryUseCase,
  );

  runApp(CalculatorApp(notifier: notifier));
}

class CalculatorApp extends StatelessWidget {
  final CalculatorNotifier notifier;

  const CalculatorApp({super.key, required this.notifier});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFFFA000),
        useMaterial3: true,
      ),
      home: CalculatorPage(notifier: notifier),
    );
  }
}
