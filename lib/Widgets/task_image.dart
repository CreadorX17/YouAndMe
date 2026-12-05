import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Services/task_image_service.dart';
import '../Theme/app_theme.dart';
import '../l10n/l10n_x.dart';

/// Imagen guardada de una tarea. Las direcciones son temporales (1 h): se guardan 50 min en memoria.
class TaskImageView extends StatefulWidget {
  const TaskImageView({
    super.key,
    required this.path,
    required this.semanticLabel,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 12,
  });
  final String path;
  final String semanticLabel;
  final double? width, height;
  final BoxFit fit;
  final double radius;

  @override
  State<TaskImageView> createState() => _TaskImageViewState();
}

class _TaskImageViewState extends State<TaskImageView> {
  static final Map<String, ({String url, DateTime at})> _urls = {};
  late Future<String> _url = _load();

  Future<String> _load() async {
    final hit = _urls[widget.path];
    if (hit != null && DateTime.now().difference(hit.at) < const Duration(minutes: 50)) return hit.url;
    final url = await context.read<TaskImageService>().urlFor(widget.path);
    _urls[widget.path] = (url: url, at: DateTime.now());
    return url;
  }

  void _retry() => setState(() {
        _urls.remove(widget.path);
        _url = _load();
      });

  @override
  void didUpdateWidget(TaskImageView old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) _url = _load();
  }

  Widget _box(Widget child) => ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: Container(
          width: widget.width,
          height: widget.height,
          color: context.scheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: child,
        ),
      );

  Widget _error() {
    final l = context.l;
    final small = (widget.width ?? 200) < 120;
    return Semantics(
      button: true,
      label: l.imageLoadError,
      child: InkWell(
        onTap: _retry,
        child: _box(
          Padding(
            padding: const EdgeInsets.all(8),
            child: small
                ? Icon(Icons.refresh_rounded, color: context.tones.accentText)
                : Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.broken_image_outlined, color: context.tones.accentText),
                    const SizedBox(height: 6),
                    Text(l.imageLoadError, textAlign: TextAlign.center, style: context.text.bodySmall),
                  ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _url,
      builder: (context, snap) {
        if (snap.hasError) return _error();
        if (!snap.hasData) {
          return _box(const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)));
        }
        return Semantics(
          image: true,
          label: widget.semanticLabel,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: Image.network(
              snap.data!,
              width: widget.width,
              height: widget.height,
              fit: widget.fit,
              excludeFromSemantics: true,
              loadingBuilder: (c, child, p) => p == null
                  ? child
                  : _box(const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))),
              errorBuilder: (c, e, s) => _error(),
            ),
          ),
        );
      },
    );
  }
}

/// Imagen a pantalla completa, con zoom.
Future<void> showTaskImage(BuildContext context, {required String path, required String title}) {
  return Navigator.of(context).push(MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: InteractiveViewer(
        maxScale: 5,
        child: Center(
          child: TaskImageView(
            path: path,
            semanticLabel: context.l.imageViewLabel(title),
            fit: BoxFit.contain,
            radius: 0,
          ),
        ),
      ),
    ),
  ));
}
