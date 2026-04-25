import 'package:flutter/material.dart';

enum CalcButtonKind { digit, operator, function }

class CalcButton extends StatelessWidget {
  const CalcButton({
    super.key,
    required this.label,
    required this.kind,
    required this.onPressed,
  });

  final String label;
  final CalcButtonKind kind;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color bgColor = switch (kind) {
      CalcButtonKind.operator => const Color(0xFFFFA000),
      CalcButtonKind.function => const Color(0xFF4A4A4A),
      CalcButtonKind.digit => const Color(0xFF2A2A2A),
    };

    final Color fgColor = switch (kind) {
      CalcButtonKind.operator => Colors.black,
      _ => Colors.white,
    };

    const double height = 52;

    return SizedBox(
      height: height,
      child: FilledButton(
        key: ValueKey('btn_$label'),
        style: FilledButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
