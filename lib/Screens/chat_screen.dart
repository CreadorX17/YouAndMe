import 'package:flutter/material.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/narrow.dart';
import '../l10n/l10n_x.dart';

/// Chat de la dinámica: sirve para hablar a distancia y no se bloquea con el semáforo.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    context.appRead.sendMessage(t);
    _text.clear();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  String _dayLabel(DateTime d) {
    final l = context.l;
    final today = dateOnly(DateTime.now());
    final day = dateOnly(d);
    if (day == today) return l.chatToday;
    if (day == today.subtract(const Duration(days: 1))) return l.chatYesterday;
    return fmtDate(d);
  }

  Future<void> _delete(ChatMessage m) async {
    final l = context.l;
    final app = context.appRead;
    if (await confirm(context, l.chatDeleteTitle, l.chatDeleteBody, ok: l.delete)) app.deleteMessage(m);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final me = app.activeMember?.id;
    final messages = app.chat.reversed.toList(); // el más reciente abajo (la lista va invertida)
    // Todo lo que llega con el chat abierto cuenta como leído.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.appRead.markChatSeen();
    });
    final scheme = context.scheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.chatTitle)),
      body: Column(children: [
        Expanded(
          child: messages.isEmpty
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.chatEmpty, textAlign: TextAlign.center)))
              : ListView.builder(
                  controller: _scroll,
                  reverse: true,
                  padding: pagePad(context, h: 12, top: 8, bottom: 8),
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    final m = messages[i];
                    final older = i + 1 < messages.length ? messages[i + 1] : null;
                    final newDay = older == null || dateOnly(older.at) != dateOnly(m.at);
                    final mine = m.authorId == me;
                    final showName = !mine && (newDay || older.authorId != m.authorId);
                    return Column(children: [
                      if (newDay)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(_dayLabel(m.at), style: context.text.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                        ),
                      _Bubble(
                        message: m,
                        mine: mine,
                        name: showName ? app.nameOf(m.authorId) : null,
                        onLongPress: mine ? () => _delete(m) : null,
                      ),
                    ]);
                  },
                ),
        ),
        Material(
          color: scheme.surfaceContainerLow,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: pagePad(context, h: 12, top: 8, bottom: 8),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 2000,
                    buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(hintText: l.chatHint, border: const OutlineInputBorder(), isDense: true),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: l.chatSend,
                  style: IconButton.styleFrom(fixedSize: const Size(48, 48)),
                  icon: const Icon(Icons.send_rounded),
                  onPressed: _send,
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine, this.name, this.onLongPress});
  final ChatMessage message;
  final bool mine;
  final String? name;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final bg = mine ? scheme.primaryContainer : scheme.surfaceContainerHigh;
    final fg = mine ? scheme.onPrimaryContainer : scheme.onSurface;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8 > 560 ? 560 : MediaQuery.sizeOf(context).width * 0.8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
            if (name != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
                child: Text(name!, style: context.text.labelMedium?.copyWith(color: context.tones.accentText, fontWeight: FontWeight.w800)),
              ),
            Material(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onLongPress: onLongPress,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                    Align(alignment: Alignment.centerLeft, child: Text(message.text, style: TextStyle(color: fg, fontSize: 16, height: 1.3))),
                    const SizedBox(height: 2),
                    Text(fmtTime(message.at), style: context.text.labelSmall?.copyWith(color: fg.withValues(alpha: 0.75))),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
