import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../Screens/more_screen.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/logo_mark.dart';
import '../l10n/l10n_x.dart';
import 'app_router.dart';

/// Marco de la versión web / de escritorio: en pantallas anchas pone una barra lateral fija con todos los
/// módulos (sin pasar por «Más») y el contenido a su derecha. En el móvil y en ventanas estrechas no hace
/// nada: la app móvil queda exactamente igual.
class WebFrame extends StatefulWidget {
  const WebFrame({super.key, required this.router, required this.child});
  final GoRouter router;
  final Widget child;

  static const double wideBreakpoint = 840;
  static const double sidebarWidth = 248;

  @override
  State<WebFrame> createState() => _WebFrameState();
}

class _WebFrameState extends State<WebFrame> {
  late String _path = _current;

  String get _current => widget.router.routerDelegate.currentConfiguration.uri.path;

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_onRoute);
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_onRoute);
    super.dispose();
  }

  // El router avisa mientras se construye: se pospone el repintado al final del fotograma.
  void _onRoute() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _current == _path) return;
      setState(() => _path = _current);
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        if (c.maxWidth < WebFrame.wideBreakpoint || _path == Routes.auth || _path == Routes.setup) return widget.child;
        return Row(children: [
          _Sidebar(router: widget.router, path: _path),
          Expanded(child: widget.child),
        ]);
      });
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.router, required this.path});
  final GoRouter router;
  final String path;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = context.scheme;
    MoreModule mod(String id) => moreModules.firstWhere((m) => m.id == id);
    Widget item(IconData icon, String label, String route, {int badge = 0}) => _Item(
          icon: icon,
          label: label,
          selected: path == route,
          badge: badge,
          onTap: () => router.go(route),
        );
    final unread = context.app.unreadMessages;
    Widget moduleItem(MoreModule m) =>
        item(m.icon, m.label(l), m.route ?? Routes.soon(m.id), badge: m.id == 'chat' ? unread : 0);
    const mainIds = ['summary', 'rewards'];
    final account = ['safety', 'people', 'settings'].map(mod);
    final others = moreModules.where(
        (m) => moduleAvailable(context, m) && !mainIds.contains(m.id) && !['safety', 'people', 'settings'].contains(m.id));

    return Material(
      color: scheme.surfaceContainerLow,
      child: Container(
        width: WebFrame.sidebarWidth,
        decoration: BoxDecoration(border: Border(right: BorderSide(color: scheme.outlineVariant))),
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              child: Row(children: [
                const LogoMark(size: 34),
                const SizedBox(width: 10),
                Flexible(child: Text(l.appName, overflow: TextOverflow.ellipsis, style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(12, 0, 12, 12), children: [
                _Section(l.navSectionMain),
                item(Icons.home_rounded, l.navHome, Routes.home),
                item(Icons.checklist_rounded, l.navTasks, Routes.tasks),
                item(Icons.school_rounded, l.navTrain, Routes.train),
                for (final id in mainIds) moduleItem(mod(id)),
                const SizedBox(height: 8),
                _Section(l.navSectionModules),
                for (final m in others) moduleItem(m),
              ]),
            ),
            // Seguridad y ajustes siempre a mano, abajo, sin tener que desplazar la lista.
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: scheme.outlineVariant))),
              child: Column(children: [for (final m in account) moduleItem(m)]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Text(text, style: context.text.labelMedium?.copyWith(color: context.scheme.onSurfaceVariant, letterSpacing: 0.6)),
      );
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.label, required this.selected, required this.onTap, this.badge = 0});
  final int badge;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: ListTile(
        dense: true,
        minVerticalPadding: 0,
        visualDensity: const VisualDensity(vertical: 0),
        selected: selected,
        selectedTileColor: scheme.primaryContainer,
        selectedColor: scheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, size: 22),
        minLeadingWidth: 24,
        title: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
        trailing: badge > 0 ? Badge(label: Text('$badge')) : null,
        onTap: onTap,
      ),
    );
  }
}
