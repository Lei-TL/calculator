import 'package:flutter/material.dart';
import '../notifier/calculator_notifier.dart';
import '../widgets/calc_button.dart';

class CalculatorPage extends StatefulWidget {
  final CalculatorNotifier notifier;

  const CalculatorPage({super.key, required this.notifier});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  bool isScientificMode = false;

  @override
  Widget build(BuildContext context) {
    final standardRows = const <List<String>>[
      ['C', '±', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['⌫', '0', '.', '='],
    ];

    final scientificButtons = const [
      'sin',
      'cos',
      'tan',
      'log',
      'ln',
      'x²',
      '√x',
      '1/x',
    ];

    final memoryButtons = const ['MC', 'MR', 'M+', 'M-'];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 40,
        actions: [
          IconButton(
            icon: Icon(
              isScientificMode ? Icons.science : Icons.science_outlined,
              size: 20,
              color: isScientificMode
                  ? const Color(0xFFFFA000)
                  : Colors.white54,
            ),
            onPressed: () =>
                setState(() => isScientificMode = !isScientificMode),
            tooltip: 'Toggle Scientific Mode',
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.notifier,
          builder: (context, _) {
            final state = widget.notifier.state;
            return Column(
              children: [
                // History Section
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                    width: double.infinity,
                    child: Stack(
                      children: [
                        ListView.builder(
                          reverse: true,
                          itemCount: state.history.length,
                          itemBuilder: (context, index) {
                            final equation = state.history[index];
                            return InkWell(
                              onTap: () =>
                                  widget.notifier.reuseHistory(equation),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Text(
                                  equation,
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.4),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        if (state.history.isNotEmpty)
                          Positioned(
                            left: 0,
                            top: 0,
                            child: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 16,
                                color: Colors.white24,
                              ),
                              onPressed: () => widget.notifier.clearHistory(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Display Section
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 2,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (state.accumulator != null &&
                            state.pendingOperator != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              '${state.accumulator} ${state.pendingOperator}',
                              style: const TextStyle(
                                color: Colors.white24,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        if (state.memoryValue != 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              'M: ${state.memoryValue}',
                              style: const TextStyle(
                                color: Color(0xFFFFA000),
                                fontSize: 10,
                              ),
                            ),
                          ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.bottomRight,
                          child: Text(
                            key: const ValueKey('display'),
                            state.display,
                            maxLines: 1,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Scientific & Memory Buttons
                if (isScientificMode)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          ...memoryButtons.map((key) => _buildSmallButton(key)),
                          const SizedBox(width: 4),
                          Container(
                            width: 1,
                            height: 18,
                            color: Colors.white12,
                          ),
                          const SizedBox(width: 4),
                          ...scientificButtons.map(
                            (key) => _buildSmallButton(key),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Standard Keypad
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                  child: Column(
                    children: [
                      for (final row in standardRows)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              for (final key in row)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: CalcButton(
                                      label: key,
                                      kind: _buttonKind(key),
                                      onPressed: () =>
                                          widget.notifier.onKeyPress(key),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSmallButton(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: 32,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.white24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          onPressed: () => widget.notifier.onKeyPress(label),
          child: Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
      ),
    );
  }

  CalcButtonKind _buttonKind(String key) {
    if (key == 'C' || key == '±' || key == '%' || key == '⌫')
      return CalcButtonKind.function;
    if (key == '÷' || key == '×' || key == '−' || key == '+' || key == '=')
      return CalcButtonKind.operator;
    return CalcButtonKind.digit;
  }
}
