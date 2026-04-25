class CalculatorState {
  final String display;
  final String expression; // For future full expression support
  final double? accumulator;
  final String? pendingOperator;
  final bool isEntering;

  final List<String> history;
  final double memoryValue;

  const CalculatorState({
    this.display = '0',
    this.expression = '',
    this.accumulator,
    this.pendingOperator,
    this.isEntering = false,
    this.history = const [],
    this.memoryValue = 0,
  });

  CalculatorState copyWith({
    String? display,
    String? expression,
    double? accumulator,
    String? pendingOperator,
    bool? isEntering,
    List<String>? history,
    double? memoryValue,
  }) {
    return CalculatorState(
      display: display ?? this.display,
      expression: expression ?? this.expression,
      accumulator: accumulator ?? this.accumulator,
      pendingOperator: pendingOperator ?? this.pendingOperator,
      isEntering: isEntering ?? this.isEntering,
      history: history ?? this.history,
      memoryValue: memoryValue ?? this.memoryValue,
    );
  }

  bool get isError => display == 'Error';
}
