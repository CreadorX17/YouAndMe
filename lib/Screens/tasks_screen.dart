import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/presets.dart';
import '../Models/util.dart';
import '../Services/task_image_service.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/pet_switcher.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/proof_flow.dart';
import '../l10n/l10n_x.dart';
import 'task_tile.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final handler = app.activeIsHandler;
    final tabs = [l.tabToday, l.tabAll, if (handler) l.tabReview];
    return DefaultTabController(
      key: ValueKey(tabs.length),
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(title: Text(l.tasksTitle), actions: const [PetSwitcher()], bottom: TabBar(tabs: [for (final t in tabs) Tab(text: t)])),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => editTask(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(handler ? l.newTask : l.proposeTask),
        ),
        body: TabBarView(children: [
          const _TodayTab(),
          const _AllTab(),
          if (handler) const _ReviewTab(),
        ]),
      ),
    );
  }
}

class _TodayTab extends StatelessWidget {
  const _TodayTab();
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final pet = app.focusPet;
    final today = DateTime.now();
    if (pet == null) return Center(child: Text(l.homeNoPets));
    final must = app.tasksOn(pet.id, today, extra: false);
    final extra = app.tasksOn(pet.id, today, extra: true);
    if (must.isEmpty && extra.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(app.activeIsHandler ? l.tasksEmptyHint : l.tasksEmptyPet, textAlign: TextAlign.center)));
    }
    return ListView(padding: pagePad(context, bottom: 96), children: [
      if (must.isNotEmpty) _Header(l.sectionMandatory),
      for (final t in must) TaskTile(task: t, day: today),
      if (extra.isNotEmpty) _Header(l.sectionExtra),
      for (final t in extra) TaskTile(task: t, day: today),
    ]);
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
        child: Text(text, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
      );
}

class _AllTab extends StatelessWidget {
  const _AllTab();
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final unit = context.unit;
    final all = app.data.tasks.where((t) => !t.proposed).toList();
    final today = DateTime.now();
    // Quien obedece ve primero lo que vence antes, y puede marcar lo suyo por adelantado.
    DateTime? mine(TaskItem t) =>
        !app.activeIsHandler && t.assigneeId == app.activeMember?.id ? t.nextDueDay(today) : null;
    if (!app.activeIsHandler) {
      final never = DateTime(9999);
      all.sort((a, b) {
        final x = mine(a) ?? never, y = mine(b) ?? never;
        final xPast = x.isBefore(dateOnly(today)), yPast = y.isBefore(dateOnly(today));
        if (xPast != yPast) return xPast ? 1 : -1;
        return x.compareTo(y);
      });
    }
    if (all.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(app.activeIsHandler ? l.tasksEmptyHint : l.tasksEmptyPet, textAlign: TextAlign.center)));
    }
    return ListView(padding: pagePad(context, bottom: 96), children: [
      for (final t in all)
        if (mine(t) case final day?)
          TaskTile(task: t, day: day, showDay: true)
        else
          Card(
            child: ListTile(
              title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text([
                if (t.description.isNotEmpty) '${t.description}\n',
                t.extra ? l.kindExtra : l.kindMandatory,
                categoryLabel(l, t.category),
                l.ptsPlus(t.points, unit),
                if (!t.extra && t.penalty > 0) l.ptsMinus(t.penalty, unit),
                if (t.nextDueDay(today) case final d?) MaterialLocalizations.of(context).formatMediumDate(d),
                if (t.hasDeadline)
                  l.taskUntil(MaterialLocalizations.of(context)
                      .formatTimeOfDay(TimeOfDay.fromDateTime(t.deadlineOn(today)!))),
              ].join(' · ').replaceFirst('\n · ', '\n')),
              trailing: app.activeIsHandler ? const Icon(Icons.edit_outlined) : null,
              onTap: app.activeIsHandler ? () => editTask(context, task: t) : null,
            ),
          ),
    ]);
  }
}

class _ReviewTab extends StatelessWidget {
  const _ReviewTab();
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final unit = context.unit;
    final reviews = app.pendingReviews;
    final proposals = app.proposals;
    final missed = <(TaskItem, Completion)>[
      for (final t in app.data.tasks)
        for (final c in t.completions)
          if (c.status == 'missed' && DateTime.now().difference(DateTime.tryParse(c.day) ?? DateTime(2000)).inDays < 7) (t, c),
    ];
    if (reviews.isEmpty && proposals.isEmpty && missed.isEmpty) {
      return Center(child: Text(l.homeNothingToday));
    }
    return ListView(padding: pagePad(context, bottom: 96), children: [
      if (reviews.isNotEmpty) _Header(l.tabReview),
      for (final (t, c) in reviews)
        Card(
          child: ListTile(
            title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text([
              l.reviewFrom(app.nameOf(t.assigneeId)),
              if (t.requiresPhoto && app.proofOf(c) == null) l.proofGone,
            ].join(' · ')),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              if (app.proofOf(c) case final proof?)
                IconButton.filledTonal(tooltip: l.proofView, icon: const Icon(Icons.photo_rounded), onPressed: () => showProof(context, proof, t.title)),
              IconButton(tooltip: l.reject, icon: const Icon(Icons.close_rounded), onPressed: () => app.reviewCompletion(t, c, false)),
              IconButton.filled(tooltip: l.approve, icon: const Icon(Icons.check_rounded), onPressed: () => app.reviewCompletion(t, c, true)),
            ]),
          ),
        ),
      if (proposals.isNotEmpty) _Header(l.tabProposals),
      for (final t in proposals)
        Card(
          child: ListTile(
            title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(l.proposalFrom(app.nameOf(t.assigneeId))),
            trailing: FilledButton(onPressed: () => acceptProposal(context, t), child: Text(l.accept)),
            onLongPress: app.activeIsHandler
                ? () async {
                    if (await confirm(context, l.deleteItemTitle(t.title), l.deleteItemBody, ok: l.delete)) app.deleteTask(t.id);
                  }
                : null,
          ),
        ),
      if (missed.isNotEmpty) _Header(l.recentMissed),
      for (final (t, c) in missed)
        Card(
          child: ListTile(
            title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text('${c.day} · ${l.ptsMinus(t.penalty, unit)}'),
            trailing: TextButton(onPressed: () => app.forgive(t, c), child: Text(l.forgive)),
          ),
        ),
    ]);
  }
}

Future<void> acceptProposal(BuildContext context, TaskItem t) async {
  final l = context.l;
  final app = context.appRead;
  final r = await showFormSheet(context, title: l.accept, fields: [
    FieldSpec('kind', l.taskKind, FieldKind.choice,
        initial: 'mandatory', options: [Opt('mandatory', l.kindMandatory), Opt('extra', l.kindExtra)]),
    FieldSpec('points', l.taskPointsField, FieldKind.number, initial: t.points),
    FieldSpec('penalty', l.taskPenaltyField, FieldKind.number, initial: 0),
  ]);
  if (r == null || !context.mounted) return;
  app.acceptProposal(t,
      points: (r['points'] as int).clamp(0, 9999), penalty: (r['penalty'] as int).clamp(0, 9999), extra: r['kind'] == 'extra');
}

/// Sube la imagen con un aviso de progreso. Devuelve la ruta guardada, o null si falló (ya avisó).
Future<String?> _uploadTaskImage(BuildContext context, PickedImage image) async {
  final l = context.l;
  final service = context.read<TaskImageService>();
  final dynamicId = context.appRead.settings.dynamicId;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3)),
          const SizedBox(width: 16),
          Expanded(child: Text(l.imageUploading)),
        ]),
      ),
    ),
  );
  String? path;
  String? problem;
  try {
    if (dynamicId.isEmpty) throw TaskImageException(TaskImageFailure.offline);
    path = await service.upload(dynamicId, image);
  } on TaskImageException catch (e) {
    problem = switch (e.failure) {
      TaskImageFailure.tooBig => l.imageErrorTooBig,
      TaskImageFailure.denied => l.imageErrorDenied,
      TaskImageFailure.offline => l.imageErrorOffline,
    };
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
  if (problem != null && context.mounted) toast(context, problem);
  return path;
}

/// Crea o edita una tarea. Quien obedece solo propone: sin descuento y sin elegir a quién.
Future<void> editTask(BuildContext context, {TaskItem? task}) async {
  final l = context.l;
  final app = context.appRead;
  final handler = app.activeIsHandler;
  final pets = app.petLike;
  final isNew = task == null;
  final r = await showFormSheet(
    context,
    title: isNew ? (handler ? l.newTask : l.proposeTask) : l.editTask,
    canDelete: !isNew,
    fields: [
      FieldSpec('title', l.taskTitleField, FieldKind.text, initial: task?.title, required: true),
      FieldSpec('description', l.taskDescriptionField, FieldKind.multiline, initial: task?.description),
      FieldSpec('category', l.taskCategory, FieldKind.choice,
          initial: task?.category ?? 'routine',
          options: [for (final c in taskCategoryIds) Opt(c, categoryLabel(l, c))]),
      if (handler) FieldSpec('image', l.taskImage, FieldKind.image, initial: task?.imagePath),
      if (handler && pets.isNotEmpty)
        FieldSpec('assignee', l.taskAssignee, FieldKind.choice,
            initial: task?.assigneeId ?? pets.first.id, options: [for (final m in pets) Opt(m.id, m.display)]),
      if (handler)
        FieldSpec('kind', l.taskKind, FieldKind.choice,
            initial: (task?.extra ?? false) ? 'extra' : 'mandatory',
            options: [Opt('mandatory', l.kindMandatory), Opt('extra', l.kindExtra)]),
      FieldSpec('recurrence', l.taskRepeat, FieldKind.choice,
          initial: task?.recurrence ?? 'daily',
          options: [Opt('daily', l.repDaily), Opt('weekly', l.repWeekly), Opt('monthly', l.repMonthly), Opt('once', l.repOnce)]),
      FieldSpec('weekdays', l.taskWeekdays, FieldKind.chips,
          initial: [for (final d in task?.weekdays ?? const <int>[]) '$d'],
          options: [for (var d = 1; d <= 7; d++) Opt('$d', weekdayLetter(l, d))],
          visibleIf: (key: 'recurrence', any: {'weekly'})),
      FieldSpec('monthDay', l.taskMonthDay, FieldKind.number,
          initial: (task != null && task.monthDay > 0) ? task.monthDay : (task?.createdAt.day ?? DateTime.now().day),
          visibleIf: (key: 'recurrence', any: {'monthly'})),
      FieldSpec('dueDay', l.taskDueDay, FieldKind.date, initial: task?.dueDay ?? dateOnly(DateTime.now()),
          visibleIf: (key: 'recurrence', any: {'once'})),
      if (handler) FieldSpec('dueTime', l.taskDeadline, FieldKind.time, initial: task?.dueMinutes ?? -1, hint: l.taskDeadlineHint),
      if (handler) FieldSpec('points', l.taskPointsField, FieldKind.number, initial: task?.points ?? 1),
      if (handler) FieldSpec('penalty', l.taskPenaltyField, FieldKind.number, initial: task?.penalty ?? 0, hint: l.taskPenaltyNote),
      if (handler)
        FieldSpec('approval', l.taskRequiresApproval, FieldKind.switcher,
            initial: task?.requiresApproval ?? false, hint: l.taskRequiresApprovalHint),
      if (handler)
        FieldSpec('photo', l.taskRequiresPhoto, FieldKind.switcher, initial: task?.requiresPhoto ?? false, hint: l.taskRequiresPhotoHint),
      if (!handler) FieldSpec('note', '', FieldKind.switcher, initial: true, hint: l.taskProposeNote),
    ],
  );
  if (r == null || !context.mounted) return;
  if (r[deleteKey] == true) {
    app.deleteTask(task!.id);
    return;
  }
  var imagePath = task?.imagePath ?? '';
  if (handler) {
    final img = r['image'];
    if (img is PickedImage) {
      final uploaded = await _uploadTaskImage(context, img);
      if (!context.mounted) return;
      if (uploaded != null) {
        if (imagePath.isNotEmpty) context.read<TaskImageService>().remove(imagePath);
        imagePath = uploaded;
      }
    } else if (img == null && imagePath.isNotEmpty) {
      context.read<TaskImageService>().remove(imagePath);
      imagePath = '';
    }
  }
  final weekdays = [for (final s in (r['weekdays'] as List<String>)) int.parse(s)]..sort();
  if (r['recurrence'] == 'weekly' && weekdays.isEmpty) weekdays.add(DateTime.now().weekday);
  final extra = handler ? r['kind'] == 'extra' : false;
  final points = handler ? ((r['points'] as int).clamp(0, 9999)) : 1;
  final penalty = handler && !extra ? ((r['penalty'] as int).clamp(0, 9999)) : 0;
  final recurrence = r['recurrence'] as String;
  final monthDay = (r['monthDay'] as int).clamp(1, 31);
  final dueDay = (r['dueDay'] as DateTime?) ?? dateOnly(DateTime.now());
  final dueMinutes = handler ? ((r['dueTime'] as int?) ?? -1) : (task?.dueMinutes ?? -1);
  if (isNew) {
    app.addTask(TaskItem(
      title: r['title'] as String,
      description: r['description'] as String,
      category: r['category'] as String,
      assigneeId: handler ? ((r['assignee'] as String?) ?? '') : (app.activeMember?.id ?? ''),
      recurrence: recurrence,
      weekdays: weekdays,
      monthDay: monthDay,
      imagePath: imagePath,
      points: points,
      extra: extra,
      penalty: penalty,
      requiresApproval: handler ? r['approval'] == true : false,
      requiresPhoto: handler && r['photo'] == true,
      dueDay: recurrence == 'once' ? dateOnly(dueDay) : null,
      dueMinutes: dueMinutes,
    ));
    toast(context, handler ? l.taskSaved : l.taskProposedToast);
  } else {
    task
      ..title = r['title'] as String
      ..description = r['description'] as String
      ..category = r['category'] as String
      ..assigneeId = (r['assignee'] as String?) ?? task.assigneeId
      ..recurrence = recurrence
      ..weekdays = weekdays
      ..monthDay = monthDay
      ..imagePath = imagePath
      ..points = points
      ..extra = extra
      ..penalty = penalty
      ..requiresApproval = r['approval'] == true
      ..requiresPhoto = handler ? r['photo'] == true : task.requiresPhoto
      ..dueMinutes = dueMinutes;
    task.dueDay = recurrence == 'once' ? dateOnly(dueDay) : task.dueDay;
    app.commit();
  }
}
