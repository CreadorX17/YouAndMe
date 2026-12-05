import 'package:flutter/material.dart';

import '../Models/member.dart';
import '../l10n/l10n_x.dart';
import 'app_scope.dart';

/// Para quien guía (Dom): elige de qué mascota se ven puntos, tareas y resumen.
/// Solo aparece cuando hay más de una mascota.
class PetSwitcher extends StatelessWidget {
  const PetSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final pets = app.petLike;
    final current = app.focusPet;
    if (!app.activeIsHandler || pets.length < 2 || current == null) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      tooltip: context.l.showingPet(current.display),
      onSelected: context.appRead.setFocusPet,
      itemBuilder: (_) => [
        for (final Member m in pets)
          CheckedPopupMenuItem(value: m.id, checked: m.id == current.id, child: Text('${m.emoji}  ${m.display}')),
      ],
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(backgroundColor: Color(current.color).withValues(alpha: 0.3), child: Text(current.emoji)),
          const Icon(Icons.arrow_drop_down_rounded),
        ]),
      ),
    );
  }
}
