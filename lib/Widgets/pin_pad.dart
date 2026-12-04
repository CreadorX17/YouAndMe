import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Theme/app_theme.dart';

/// Teclado numérico propio: no usa campos de texto ni teclado del sistema.
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.onSubmit, this.minLength = 4, this.maxLength = 6, this.error});
  final void Function(String pin) onSubmit;
  final int minLength, maxLength;
  final String? error;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String pin = '';

  void _tap(String d) {
    if (pin.length >= widget.maxLength) return;
    HapticFeedback.selectionClick();
    setState(() => pin += d);
  }

  void _back() {
    if (pin.isEmpty) return;
    setState(() => pin = pin.substring(0, pin.length - 1));
  }

  void _ok() {
    if (pin.length < widget.minLength) return;
    final p = pin;
    setState(() => pin = '');
    widget.onSubmit(p);
  }

  @override
  Widget build(BuildContext context) {
    Widget key(String label, VoidCallback onTap, {IconData? icon, String? semantics}) => Padding(
          padding: const EdgeInsets.all(6),
          child: Semantics(
            button: true,
            label: semantics ?? label,
            excludeSemantics: true,
            child: Material(
              color: context.scheme.surfaceContainerHigh,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox.square(
                  dimension: 68,
                  child: Center(
                    child: icon != null
                        ? Icon(icon)
                        : Text(label, style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
            ),
          ),
        );

    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < widget.maxLength; i++)
          Container(
            margin: const EdgeInsets.all(5),
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < pin.length ? context.scheme.primary : context.scheme.outlineVariant,
            ),
          ),
      ]),
      SizedBox(
        height: 28,
        child: widget.error == null
            ? null
            : Center(child: Text(widget.error!, style: TextStyle(color: context.scheme.error))),
      ),
      for (final row in const [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
      ])
        Row(mainAxisSize: MainAxisSize.min, children: [for (final d in row) key(d, () => _tap(d))]),
      Row(mainAxisSize: MainAxisSize.min, children: [
        key('⌫', _back, icon: Icons.backspace_outlined),
        key('0', () => _tap('0')),
        key('OK', _ok, icon: Icons.check_rounded),
      ]),
    ]);
  }
}
