import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../l10n/l10n_x.dart';
import 'app_router.dart';

/// Barra inferior en móvil y barra lateral en pantallas anchas (uso en PC / web).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const double wideBreakpoint = 840;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final dests = [
      (Icons.home_outlined, Icons.home_rounded, l.navHome),
      (Icons.checklist_outlined, Icons.checklist_rounded, l.navTasks),
      (Icons.school_outlined, Icons.school_rounded, l.navTrain),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, l.navMore),
    ];
    void go(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);

    final body = Column(children: [
      const _PauseBanner(),
      Expanded(child: shell),
    ]);

    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth >= wideBreakpoint) {
        return Scaffold(
          body: Row(children: [
            NavigationRail(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: go,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in dests)
                  NavigationRailDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: Text(d.$3)),
              ],
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: body),
              ),
            ),
          ]),
        );
      }
      // En el móvil también se cambia de pestaña deslizando a izquierda o derecha.
      void swipe(DragEndDetails d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() < 400) return;
        final next = shell.currentIndex + (v < 0 ? 1 : -1);
        if (next >= 0 && next < dests.length) go(next);
      }

      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: GestureDetector(behavior: HitTestBehavior.translucent, onHorizontalDragEnd: swipe, child: body),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: go,
          destinations: [
            for (final d in dests)
              NavigationDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: d.$3),
          ],
        ),
      );
    });
  }
}

class _PauseBanner extends StatelessWidget {
  const _PauseBanner();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final p = app.pause;
    if (p == null) return const SizedBox.shrink();
    final l = context.l;
    final red = p.level == 'red';
    final tone = red ? context.tones.red : context.tones.yellow;
    final who = app.nameOf(p.byId);
    return Material(
      color: tone.bg,
      child: InkWell(
        onTap: () => context.push(Routes.safety),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Icon(red ? Icons.pause_circle_rounded : Icons.warning_amber_rounded, color: tone.fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(red ? l.pauseBannerRed(who) : l.pauseBannerYellow(who),
                  style: TextStyle(color: tone.fg, fontWeight: FontWeight.w800)),
            ),
            Icon(Icons.chevron_right_rounded, color: tone.fg),
          ]),
        ),
      ),
    );
  }
}
