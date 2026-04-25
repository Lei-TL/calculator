import 'dart:math' as math;
import '../entities/calculator_state.dart';

class CalculatorEngine {
  static const _maxDigits = 16;

  CalculatorState processInput(CalculatorState state, String key) {
    if (RegExp(r'^\d$').hasMatch(key)) {
      return _inputDigit(state, key);
    }

    return switch (key) {
      'C' => _clear(state),
      '⌫' => _backspace(state),
      '±' => _toggleSign(state),
      '%' => _percent(state),
      '.' => _inputDecimal(state),
      '+' || '−' || '×' || '÷' => _inputOperator(state, key),
      '=' => _evaluate(state),
      // Memory
      'M+' => _memoryAdd(state),
      'M-' => _memorySubtract(state),
      'MR' => _memoryRecall(state),
      'MC' => _memoryClear(state),
      // Scientific
      'sin' || 'cos' || 'tan' || 'log' || 'ln' || 'x²' || '√x' || '1/x' => _scientific(state, key),
      _ => state,
    };
  }

  CalculatorState _clear(CalculatorState state) {
    return CalculatorState(
      history: state.history,
      memoryValue: state.memoryValue,
    );
  }

  CalculatorState _inputDigit(CalculatorState state, String digit) {
    if (state.isError) return _inputDigit(_clear(state), digit);

    if (!state.isEntering || state.display == '0') {
      return state.copyWith(display: digit, isEntering: true);
    }

    if (state.display.replaceAll(RegExp(r'[^\d]'), '').length >= _maxDigits) {
      return state;
    }

    return state.copyWith(display: state.display + digit);
  }

  CalculatorState _inputDecimal(CalculatorState state) {
    if (state.isError) return _inputDecimal(_clear(state));

    if (!state.isEntering) {
      return state.copyWith(display: '0.', isEntering: true);
    }

    if (state.display.contains('.')) return state;
    return state.copyWith(display: '${state.display}.');
  }

  CalculatorState _backspace(CalculatorState state) {
    if (state.isError) return _clear(state);
    if (!state.isEntering) return state;

    if (state.display.length <= 1 ||
        (state.display.length == 2 && state.display.startsWith('-'))) {
      return state.copyWith(display: '0', isEntering: false);
    }

    return state.copyWith(display: state.display.substring(0, state.display.length - 1));
  }

  CalculatorState _toggleSign(CalculatorState state) {
    if (state.isError) return _clear(state);
    if (state.display == '0') return state;

    final newDisplay = state.display.startsWith('-')
        ? state.display.substring(1)
        : '-${state.display}';

    return state.copyWith(display: newDisplay, isEntering: true);
  }

  CalculatorState _inputOperator(CalculatorState state, String op) {
    if (state.isError) return _clear(state);

    final currentVal = double.tryParse(state.display) ?? 0;
    
    // If we already have a pending operator and we are entering a new number, 
    // evaluate the previous operation first
    if (state.accumulator != null && state.pendingOperator != null && state.isEntering) {
      final newState = _evaluate(state);
      if (newState.isError) return newState;
      return newState.copyWith(
        accumulator: double.tryParse(newState.display),
        pendingOperator: op,
        isEntering: false,
      );
    }

    return state.copyWith(
      accumulator: currentVal,
      pendingOperator: op,
      isEntering: false,
    );
  }

  CalculatorState _evaluate(CalculatorState state) {
    if (state.isError) return _clear(state);
    if (state.pendingOperator == null || state.accumulator == null) return state;

    final left = state.accumulator!;
    final right = double.tryParse(state.display) ?? 0;
    final op = state.pendingOperator!;

    double? result;
    switch (op) {
      case '+': result = left + right; break;
      case '−': result = left - right; break;
      case '×': result = left * right; break;
      case '÷': result = right == 0 ? null : left / right; break;
    }

    if (result == null) return state.copyWith(display: 'Error', accumulator: null, pendingOperator: null);

    final formattedResult = _formatNumber(result);
    final equation = '${_formatNumber(left)} $op ${_formatNumber(right)} = $formattedResult';

    return state.copyWith(
      display: formattedResult,
      accumulator: result,
      pendingOperator: null,
      isEntering: false,
      history: [equation, ...state.history],
    );
  }

  CalculatorState _percent(CalculatorState state) {
    final current = double.tryParse(state.display) ?? 0;
    final result = current / 100.0;
    return state.copyWith(display: _formatNumber(result), isEntering: false);
  }

  CalculatorState _scientific(CalculatorState state, String op) {
    if (state.isError) return _clear(state);
    final current = double.tryParse(state.display) ?? 0;

    double? result;
    String label = '';

    switch (op) {
      case 'sin':
        result = math.sin(current * math.pi / 180);
        label = 'sin($current°)';
        break;
      case 'cos':
        result = math.cos(current * math.pi / 180);
        label = 'cos($current°)';
        break;
      case 'tan':
        result = math.tan(current * math.pi / 180);
        label = 'tan($current°)';
        break;
      case 'log':
        result = current > 0 ? math.log(current) / math.ln10 : null;
        label = 'log($current)';
        break;
      case 'ln':
        result = current > 0 ? math.log(current) : null;
        label = 'ln($current)';
        break;
      case 'x²':
        result = current * current;
        label = '$current²';
        break;
      case '√x':
        result = current >= 0 ? math.sqrt(current) : null;
        label = '√($current)';
        break;
      case '1/x':
        result = current != 0 ? 1 / current : null;
        label = '1/($current)';
        break;
    }

    if (result == null) return state.copyWith(display: 'Error');

    final formattedResult = _formatNumber(result);
    return state.copyWith(
      display: formattedResult,
      isEntering: false,
      history: ['$label = $formattedResult', ...state.history],
    );
  }

  // Memory
  CalculatorState _memoryAdd(CalculatorState state) => 
    state.copyWith(memoryValue: state.memoryValue + (double.tryParse(state.display) ?? 0), isEntering: false);

  CalculatorState _memorySubtract(CalculatorState state) => 
    state.copyWith(memoryValue: state.memoryValue - (double.tryParse(state.display) ?? 0), isEntering: false);

  CalculatorState _memoryRecall(CalculatorState state) => 
    state.copyWith(display: _formatNumber(state.memoryValue), isEntering: false);

  CalculatorState _memoryClear(CalculatorState state) => 
    state.copyWith(memoryValue: 0);

  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.toInt()) return value.toInt().toString();
    
    String s = value.toStringAsPrecision(_maxDigits);
    if (s.contains('e')) return s;
    
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    return s;
  }
}
