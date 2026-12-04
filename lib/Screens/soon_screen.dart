import 'package:flutter/material.dart';

import '../l10n/l10n_x.dart';
import 'more_screen.dart';

class SoonScreen extends StatelessWidget {
  const SoonScreen({super.key, required this.moduleId});
  final String moduleId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final m = moreModules.where((e) => e.id == moduleId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(m == null ? l.comingSoon : m.label(l))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(m?.icon ?? Icons.hourglass_empty_rounded, size: 56),
            const SizedBox(height: 12),
            Text(l.comingSoon, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(l.comingSoonBody, textAlign: TextAlign.center),
          ]),
        ),
      ),
    );
  }
}
