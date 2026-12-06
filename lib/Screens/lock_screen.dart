import 'package:flutter/material.dart';

import '../Widgets/app_scope.dart';
import '../Widgets/pin_pad.dart';
import '../l10n/l10n_x.dart';
import '../Widgets/logo_mark.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool wrong = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const LogoMark(size: 88),
              const SizedBox(height: 12),
              Text(l.pinEnter, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              PinPad(
                error: wrong ? l.pinWrong : null,
                onSubmit: (pin) {
                  final ok = context.appRead.tryUnlock(pin);
                  if (!ok) setState(() => wrong = true);
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
