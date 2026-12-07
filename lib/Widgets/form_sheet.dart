import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../Models/util.dart';
import '../Services/task_image_service.dart';
import '../Theme/app_theme.dart';
import 'app_scope.dart';
import 'task_image.dart';

class Opt {
  const Opt(this.value, this.label);
  final String value, label;
}

enum FieldKind { text, multiline, number, choice, switcher, chips, tags, date, time, image, emoji }

class FieldSpec {
  const FieldSpec(
    this.key,
    this.label,
    this.kind, {
    this.initial,
    this.options = const [],
    this.hint,
    this.required = false,
    this.visibleIf,
  });
  final String key, label;
  final FieldKind kind;
  final dynamic initial;
  final List<Opt> options;
  final String? hint;
  final bool required;

  /// Solo se muestra cuando el campo `key` (una lista de opciones) vale alguno de `any`.
  final ({String key, Set<String> any})? visibleIf;
}

const deleteKey = '__delete';

/// Hoja de formulario genérica: devuelve los valores, `{deleteKey: true}` o null si se cancela.
Future<Map<String, dynamic>?> showFormSheet(
  BuildContext context, {
  required String title,
  required List<FieldSpec> fields,
  String? saveLabel,
  bool canDelete = false,
  bool confirmDelete = true,
}) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _FormSheet(title: title, fields: fields, saveLabel: saveLabel, canDelete: canDelete, confirmDelete: confirmDelete),
  );
}

class _FormSheet extends StatefulWidget {
  const _FormSheet({required this.title, required this.fields, required this.saveLabel, required this.canDelete, required this.confirmDelete});
  final String title;
  final String? saveLabel;
  final List<FieldSpec> fields;
  final bool canDelete;
  final bool confirmDelete;
  @override
  State<_FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<_FormSheet> {
  final Map<String, dynamic> values = {};
  final Map<String, TextEditingController> ctrls = {};
  String? error;

  @override
  void initState() {
    super.initState();
    for (final f in widget.fields) {
      switch (f.kind) {
        case FieldKind.text:
        case FieldKind.multiline:
        case FieldKind.number:
        case FieldKind.emoji:
          ctrls[f.key] = TextEditingController(text: f.initial?.toString() ?? '');
        case FieldKind.tags:
          ctrls[f.key] = TextEditingController(text: ((f.initial as List?) ?? const []).join(', '));
        case FieldKind.chips:
          values[f.key] = List<String>.from((f.initial as List?) ?? const []);
        case FieldKind.switcher:
          values[f.key] = (f.initial as bool?) ?? false;
        case FieldKind.choice:
          final init = f.initial?.toString();
          values[f.key] = f.options.any((o) => o.value == init) ? init : (f.required ? null : (init ?? ''));
          if (values[f.key] == null && f.options.isNotEmpty) values[f.key] = f.options.first.value;
        case FieldKind.date:
          values[f.key] = f.initial as DateTime?;
        case FieldKind.time:
          // Minutos desde medianoche, o null si no hay hora.
          values[f.key] = (f.initial is int && (f.initial as int) >= 0) ? f.initial : null;
        case FieldKind.image:
          // Ruta ya guardada (String), imagen nueva (PickedImage) o ninguna (null).
          final init = f.initial;
          values[f.key] = (init is String && init.isEmpty) ? null : init;
      }
    }
  }

  @override
  void dispose() {
    for (final c in ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _shown(FieldSpec f) {
    final c = f.visibleIf;
    return c == null || c.any.contains(values[c.key]);
  }

  void _save() {
    final out = <String, dynamic>{};
    for (final f in widget.fields) {
      if (!_shown(f)) {
        out[f.key] = _hiddenValue(f);
        continue;
      }
      switch (f.kind) {
        case FieldKind.text:
        case FieldKind.multiline:
          final t = ctrls[f.key]!.text.trim();
          if (f.required && t.isEmpty) return setState(() => error = AppLocalizations.of(context).missingField(f.label));
          out[f.key] = t;
        case FieldKind.number:
          out[f.key] = int.tryParse(ctrls[f.key]!.text.trim()) ?? 0;
        case FieldKind.emoji:
          // Un solo símbolo; si se deja vacío se mantiene el que había.
          final e = ctrls[f.key]!.text.trim();
          out[f.key] = e.isEmpty ? (f.initial?.toString() ?? '') : e.characters.first;
        case FieldKind.tags:
          out[f.key] = ctrls[f.key]!
              .text
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
        default:
          out[f.key] = values[f.key];
      }
    }
    Navigator.pop(context, out);
  }

  /// Un campo oculto devuelve su valor inicial para no perder lo que ya tenía.
  dynamic _hiddenValue(FieldSpec f) => switch (f.kind) {
        FieldKind.number => int.tryParse(f.initial?.toString() ?? '') ?? 0,
        FieldKind.chips || FieldKind.tags => <String>[...((f.initial as List?) ?? const []).map((e) => e.toString())],
        _ => f.initial,
      };

  Future<void> _pickImage(FieldSpec f, ImageSource source) async {
    final l = AppLocalizations.of(context);
    try {
      final x = await context.appRead.keepUnlocked(() => ImagePicker().pickImage(source: source, maxWidth: 1280, imageQuality: 80));
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (bytes.length > maxTaskImageBytes) return setState(() => error = l.imageErrorTooBig);
      final name = x.name.toLowerCase();
      final ext = name.endsWith('.png') ? 'png' : (name.endsWith('.webp') ? 'webp' : 'jpg');
      setState(() {
        values[f.key] = PickedImage(bytes, ext);
        error = null;
      });
    } catch (_) {
      if (mounted) setState(() => error = l.imagePickError);
    }
  }

  Widget _imageField(FieldSpec f) {
    final l = AppLocalizations.of(context);
    final v = values[f.key];
    final cameraOk = !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
    final Widget? preview = switch (v) {
      PickedImage p => ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(p.bytes, height: 160, width: double.infinity, fit: BoxFit.cover, semanticLabel: f.label),
        ),
      String path => TaskImageView(path: path, semanticLabel: f.label, height: 160, width: double.infinity),
      _ => null,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(f.label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      if (preview != null) ...[preview, const SizedBox(height: 8)],
      Wrap(spacing: 8, runSpacing: 4, children: [
        OutlinedButton.icon(
          onPressed: () => _pickImage(f, ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(l.imageFromGallery),
        ),
        if (cameraOk)
          OutlinedButton.icon(
            onPressed: () => _pickImage(f, ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(l.imageFromCamera),
          ),
        if (v != null)
          TextButton.icon(
            onPressed: () => setState(() => values[f.key] = null),
            icon: const Icon(Icons.delete_outline),
            label: Text(l.imageRemove),
          ),
      ]),
    ]);
  }

  Future<void> _pickDate(FieldSpec f) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: (values[f.key] as DateTime?) ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (d != null) setState(() => values[f.key] = d);
  }

  Future<void> _pickTime(FieldSpec f) async {
    final current = values[f.key] as int?;
    final t = await showTimePicker(
      context: context,
      initialTime: current == null ? TimeOfDay.now() : TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (t != null) setState(() => values[f.key] = t.hour * 60 + t.minute);
  }

  Widget _field(FieldSpec f) {
    switch (f.kind) {
      case FieldKind.text:
      case FieldKind.multiline:
      case FieldKind.number:
      case FieldKind.tags:
        return TextField(
          controller: ctrls[f.key],
          minLines: f.kind == FieldKind.multiline ? 3 : 1,
          maxLines: f.kind == FieldKind.multiline ? 8 : 1,
          keyboardType: f.kind == FieldKind.number
              ? const TextInputType.numberWithOptions(signed: true)
              : f.kind == FieldKind.multiline
                  ? TextInputType.multiline
                  : TextInputType.text,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: f.label + (f.required ? ' *' : ''),
            hintText: f.kind == FieldKind.tags ? (f.hint) : f.hint,
          ),
        );
      case FieldKind.choice:
        return DropdownButtonFormField<String>(
          initialValue: values[f.key] as String?,
          isExpanded: true,
          decoration: InputDecoration(labelText: f.label),
          items: [for (final o in f.options) DropdownMenuItem(value: o.value, child: Text(o.label))],
          onChanged: (v) => setState(() => values[f.key] = v),
        );
      case FieldKind.switcher:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(f.label),
          subtitle: f.hint == null ? null : Text(f.hint!),
          value: values[f.key] as bool,
          onChanged: (v) => setState(() => values[f.key] = v),
        );
      case FieldKind.chips:
        final sel = values[f.key] as List<String>;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(f.label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final o in f.options)
              FilterChip(
                label: Text(o.label),
                labelStyle: context.chipLabel(sel.contains(o.value)),
                selected: sel.contains(o.value),
                onSelected: (on) => setState(() => on ? sel.add(o.value) : sel.remove(o.value)),
              ),
          ]),
        ]);
      case FieldKind.image:
        return _imageField(f);
      case FieldKind.emoji:
        final ctrl = ctrls[f.key]!;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(f.label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(spacing: 4, runSpacing: 4, children: [
            for (final o in f.options)
              ChoiceChip(
                label: Text(o.value, style: const TextStyle(fontSize: 20)),
                tooltip: o.label,
                showCheckmark: false,
                selected: ctrl.text == o.value,
                onSelected: (_) => setState(() => ctrl.text = o.value),
              ),
          ]),
          const SizedBox(height: 8),
          TextField(
            controller: ctrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: f.hint),
          ),
        ]);
      case FieldKind.date:
        final d = values[f.key] as DateTime?;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(f.label),
          subtitle: Text(d == null ? AppLocalizations.of(context).none : fmtDate(d)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            if (d != null) IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() => values[f.key] = null)),
            const Icon(Icons.calendar_today_outlined),
          ]),
          onTap: () => _pickDate(f),
        );
      case FieldKind.time:
        final m = values[f.key] as int?;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(f.label),
          subtitle: Text(m == null
              ? (f.hint ?? AppLocalizations.of(context).none)
              : MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: m ~/ 60, minute: m % 60))),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            if (m != null)
              IconButton(
                  tooltip: AppLocalizations.of(context).clear,
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => values[f.key] = null)),
            const Icon(Icons.schedule_rounded),
          ]),
          onTap: () => _pickTime(f),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          for (final f in widget.fields)
            if (_shown(f)) ...[_field(f), const SizedBox(height: 12)],
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          if (widget.canDelete)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () async {
                  final l = AppLocalizations.of(context);
                  if (widget.confirmDelete && !await confirm(context, l.deleteThisTitle, l.deleteItemBody, ok: l.delete)) return;
                  if (context.mounted) Navigator.pop(context, {deleteKey: true});
                },
                icon: const Icon(Icons.delete_outline),
                label: Text(AppLocalizations.of(context).delete),
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              ),
            ),
          // Cancelar y Guardar en una fila; si no caben (texto grande) pasan a columna con Guardar abajo, al alcance del pulgar.
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 8,
            overflowSpacing: 8,
            overflowAlignment: OverflowBarAlignment.end,
            children: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).cancel)),
              FilledButton(onPressed: _save, child: Text(widget.saveLabel ?? AppLocalizations.of(context).save)),
            ],
          ),
        ]),
      ),
    );
  }
}

Future<bool> confirm(BuildContext context, String title, String body, {String? ok}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(AppLocalizations.of(c).cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(ok ?? AppLocalizations.of(c).confirm)),
      ],
    ),
  );
  return r ?? false;
}

void toast(BuildContext context, String msg, {String? actionLabel, VoidCallback? onAction}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg),
      // Flotante: sube el botón «+» en vez de taparlo. `persist: false` fuerza que se cierre solo
      // aunque lleve «Deshacer» (en la web se quedaba pegado a todas las pantallas).
      behavior: SnackBarBehavior.floating,
      persist: false,
      // Con «Deshacer» el aviso dura más: da tiempo a leerlo y a llegar con el pulgar.
      duration: onAction == null ? const Duration(seconds: 4) : const Duration(seconds: 7),
      action: onAction == null || actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction),
    ));
}
