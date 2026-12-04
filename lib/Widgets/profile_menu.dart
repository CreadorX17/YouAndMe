import 'package:flutter/material.dart';

import '../Models/member.dart';
import '../l10n/l10n_x.dart';
import 'app_scope.dart';

/// Cambia de perfil en este dispositivo (hasta que haya sincronización con cada móvil).
class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final a = app.activeMember;
    if (a == null) return const SizedBox.shrink();
    return PopupMenuButton<String>(
      tooltip: context.l.activeProfile,
      onSelected: context.appRead.setActiveMember,
      itemBuilder: (_) => [
        for (final Member m in app.members)
          PopupMenuItem(value: m.id, child: Text('${m.emoji}  ${m.display}')),
      ],
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: CircleAvatar(backgroundColor: Color(a.color).withValues(alpha: 0.3), child: Text(a.emoji)),
      ),
    );
  }
}
