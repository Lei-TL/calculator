import 'package:flutter/material.dart';
import '../../domain/entities/calculator_state.dart';
import '../../domain/services/calculator_engine.dart';
import '../../domain/usecases/history_usecases.dart';

class CalculatorNotifier extends ChangeNotifier {
  final CalculatorEngine _engine;
  final SaveHistoryUseCase _saveHistoryUseCase;
  final ClearHistoryUseCase _clearHistoryUseCase;
  final GetHistoryUseCase _getHistoryUseCase;

  CalculatorState _state = const CalculatorState();

  CalculatorNotifier({
    required CalculatorEngine engine,
    required SaveHistoryUseCase saveHistoryUseCase,
    required ClearHistoryUseCase clearHistoryUseCase,
    required GetHistoryUseCase getHistoryUseCase,
  }) : _engine = engine,
       _saveHistoryUseCase = saveHistoryUseCase,
       _clearHistoryUseCase = clearHistoryUseCase,
       _getHistoryUseCase = getHistoryUseCase {
    _init();
  }

  CalculatorState get state => _state;

  Future<void> _init() async {
    final history = await _getHistoryUseCase();
    _state = _state.copyWith(history: history);
    notifyListeners();
  }

  void onKeyPress(String key) {
    final oldHistory = _state.history;
    _state = _engine.processInput(_state, key);

    // If history changed, save it
    if (_state.history != oldHistory) {
      _saveHistoryUseCase(_state.history);
    }

    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _clearHistoryUseCase();
    _state = _state.copyWith(history: []);
    notifyListeners();
  }

  void reuseHistory(String equation) {
    // Basic logic to reuse: extract result or expression
    // For now, just a placeholder to show it's possible
    final parts = equation.split('=');
    if (parts.length > 1) {
      final result = parts.last.trim();
      _state = _state.copyWith(display: result, isEntering: false);
      notifyListeners();
    }
  }
}
