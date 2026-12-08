import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Services/home_widgets.dart';
import '../Services/widget_samples.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/narrow.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';

/// Los widgets disponibles: identificador en Android, nombre corto y tamaño de la vista previa en dp.
final List<(String, String Function(AppLocalizations), Size)> homeWidgetList = [
  ('tasks', (l) => l.widgetTasks, const Size(340, 184)),
  ('next', (l) => l.widgetNext, const Size(200, 200)),
  ('checkin', (l) => l.modCheckin, const Size(340, 112)),
  ('points', (l) => l.widgetPoints, const Size(200, 200)),
  ('reward', (l) => l.widgetReward, const Size(200, 200)),
  ('subMood', (l) => l.widgetSubMood, const Size(200, 200)),
  ('review', (l) => l.widgetReview, const Size(200, 200)),
  ('progress', (l) => l.widgetProgress, const Size(200, 200)),
  ('countdown', (l) => l.widgetCountdown, const Size(200, 200)),
];

/// Una columna con la vista previa de cada widget; tocarla lo añade a la pantalla de inicio.
class WidgetsScreen extends StatelessWidget {
  const WidgetsScreen({super.key});

  Future<void> _add(BuildContext context, String id) async {
    final l = context.l;
    final asked = await context.read<HomeWidgets?>()?.pin(id) ?? false;
    if (!asked && context.mounted) toast(context, l.widgetAddByHand);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final details = app.settings.widgetDetails;
    final samples = widgetSampleData(l, details: details, terms: app.settings.terms);
    // Android pinta las vistas previas con el modo claro u oscuro del teléfono.
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(l.widgetsTitle)),
      body: Builder(
        builder: (context) => ListView(
          padding: pagePad(context, h: 16, top: 8, bottom: 24, max: 440),
          children: [
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: Text(l.widgetDetailsTitle),
              subtitle: Text(l.widgetDetailsHint),
              value: details,
              onChanged: app.setWidgetDetails,
            ),
            for (final (id, name, size) in homeWidgetList)
              _Item(
                key: ValueKey(id),
                id: id,
                name: name(l),
                size: size,
                data: samples,
                version: '$details $dark ${l.localeName}',
                onAdd: () => _add(context, id),
              ),
          ],
        ),
      ),
    );
  }
}

/// Título corto, botón de añadir y el widget tal como lo pinta Android, con datos de ejemplo.
class _Item extends StatefulWidget {
  const _Item({
    super.key,
    required this.id,
    required this.name,
    required this.size,
    required this.data,
    required this.version,
    required this.onAdd,
  });

  final String id, name, version;
  final Size size;
  final Map<String, String> data;
  final VoidCallback onAdd;

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  Future<Uint8List?>? _image;
  String _drawn = '';

  Future<Uint8List?> _draw(double width) {
    final key = '${widget.version} $width';
    if (key != _drawn) {
      _drawn = key;
      _image = context.read<HomeWidgets?>()?.preview(widget.id, widget.data, width.round(), widget.size.height.round());
    }
    return _image ?? Future.value();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const SizedBox(width: 8),
            Expanded(
              child: Text(widget.name, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            IconButton.filledTonal(
              tooltip: context.l.widgetAdd(widget.name),
              icon: const Icon(Icons.add_rounded),
              onPressed: widget.onAdd,
            ),
          ]),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, box) {
            final width = math.min(widget.size.width, box.maxWidth);
            return Center(
              child: GestureDetector(
                onTap: widget.onAdd,
                excludeFromSemantics: true, // el botón ya ofrece la misma acción
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    width: width,
                    height: widget.size.height,
                    child: FutureBuilder<Uint8List?>(
                      future: _draw(width),
                      builder: (context, shot) => shot.data == null
                          ? ColoredBox(
                              color: context.scheme.surfaceContainerHigh,
                              child: Icon(Icons.widgets_rounded, size: 40, color: context.tones.accentText),
                            )
                          : Image.memory(shot.data!, fit: BoxFit.fill, gaplessPlayback: true, excludeFromSemantics: true),
                    ),
                  ),
                ),
              ),
            );
          }),
        ]),
      );
}
