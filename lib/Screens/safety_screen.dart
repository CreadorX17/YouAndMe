import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/l10n_x.dart';

/// Semáforo: cualquier persona puede pausar al instante; reanudar es una decisión consciente.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final p = app.pause;

    Widget light(Color bg, Color fg, IconData icon, String title, String desc, VoidCallback? onTap, bool selected) => Semantics(
          selected: selected,
          child: Card(
          color: bg,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22), side: selected ? BorderSide(color: fg, width: 3) : BorderSide.none),
          child: ListTile(
            minVerticalPadding: 16,
            leading: Icon(icon, color: fg, size: 32),
            title: Text(title, style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 18)),
            subtitle: desc.isEmpty ? null : Text(desc, style: TextStyle(color: fg)),
            onTap: onTap,
          ),
        ));

    return Scaffold(
      appBar: AppBar(title: Text(l.trafficLight)),
      body: ListView(padding: pagePad(context, top: 8, bottom: 8), children: [
        light(context.tones.mint.bg, context.tones.mint.fg, Icons.check_circle_rounded, l.lightGreen, '',
            p == null ? null : () => _resume(context), p == null),
        light(context.tones.yellow.bg, context.tones.yellow.fg, Icons.warning_amber_rounded, l.lightYellow, l.lightYellowDesc,
            () => app.setPause('yellow'), p?.level == 'yellow'),
        light(context.tones.red.bg, context.tones.red.fg, Icons.pause_circle_rounded, l.lightRed, l.lightRedDesc,
            () => app.setPause('red'), p?.level == 'red'),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(l.safetyNote, style: context.text.bodySmall),
        ),
        if (app.settings.safeword.isNotEmpty)
          ListTile(leading: const Icon(Icons.record_voice_over_outlined), title: Text(l.safewordRed), trailing: Text(app.settings.safeword, style: const TextStyle(fontWeight: FontWeight.w800))),
        if (app.settings.safewordYellow.isNotEmpty)
          ListTile(leading: const Icon(Icons.record_voice_over_outlined), title: Text(l.safewordYellow), trailing: Text(app.settings.safewordYellow, style: const TextStyle(fontWeight: FontWeight.w800))),
      ]),
    );
  }

  Future<void> _resume(BuildContext context) async {
    final l = context.l;
    final app = context.appRead;
    final ok = await confirm(context, l.resumeConfirmTitle, l.resumeConfirmBody, ok: l.resume);
    if (ok) app.resume();
  }
}
