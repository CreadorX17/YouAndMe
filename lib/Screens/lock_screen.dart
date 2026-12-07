import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Services/biometric_service.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/logo_mark.dart';
import '../Widgets/pin_pad.dart';
import '../l10n/l10n_x.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with WidgetsBindingObserver {
  bool wrong = false;
  bool _asking = false;

  /// Pide la huella sola una vez por cada vuelta a la app; si se cancela, queda el botón.
  bool _armed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoAsk());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // El propio diálogo del sistema puede pausar la app: eso no cuenta como salir.
    if (state == AppLifecycleState.paused && !_asking) _armed = true;
    if (state == AppLifecycleState.resumed) _autoAsk();
  }

  void _autoAsk() {
    if (!mounted || !_armed || !context.appRead.settings.biometric) return;
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    _armed = false;
    unawaited(_ask());
  }

  Future<void> _ask() async {
    if (_asking) return;
    _asking = true;
    final app = context.appRead;
    final bio = context.read<BiometricService>();
    final reason = context.l.biometricReason;
    final hasPin = app.settings.pinHash != null;
    try {
      // Sin bloqueo en el móvil ni PIN propio no habría forma de entrar.
      if (!hasPin && !await bio.canUnlock()) {
        app.setBiometric(false);
        return;
      }
      if (await bio.authenticate(reason, biometricOnly: hasPin)) app.unlockWithBiometrics();
    } finally {
      _asking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.appRead.settings;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const LogoMark(size: 88),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(s.pinHash == null ? l.lockTitle : l.pinEnter,
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
              ),
              const SizedBox(height: 16),
              if (s.pinHash != null)
                PinPad(
                  error: wrong ? l.pinWrong : null,
                  onSubmit: (pin) {
                    final ok = context.appRead.tryUnlock(pin);
                    if (!ok) setState(() => wrong = true);
                  },
                ),
              if (s.biometric) ...[
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: _ask,
                  icon: const Icon(Icons.fingerprint_rounded),
                  label: Text(l.biometricButton),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
