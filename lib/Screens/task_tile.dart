import 'package:flutter/material.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/proof_flow.dart';
import '../Widgets/task_image.dart';
import '../l10n/l10n_x.dart';
import 'tasks_screen.dart';

/// Fila de una tarea del día con su estado y el botón para marcarla.
class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, required this.day, this.showDay = false});
  final TaskItem task;
  final DateTime day;

  /// Muestra para qué día es (en listas que mezclan fechas).
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final unit = context.unit;
    final done = task.completionOn(day);
    final pending = done?.status == 'pending';
    final missed = task.missedOn(day);
    final tag = task.extra
        ? l.tagExtraBonus
        : (task.penalty > 0 ? l.tagMandatoryPenalty(task.penalty) : l.tagMandatory);
    final tone = task.extra ? context.tones.mint : context.tones.pink;
    final deadline = task.deadlineOn(day);
    final overdue = deadline != null && done == null && DateTime.now().isAfter(deadline);
    final deadlineText = deadline == null
        ? ''
        : MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(deadline));

    final today = dateOnly(DateTime.now());
    final proof = done == null ? null : app.proofOf(done);
    final withCamera = task.requiresPhoto && task.assigneeId == app.activeMember?.id;
    final past = dateOnly(day).isBefore(today);
    final date = MaterialLocalizations.of(context).formatMediumDate(day);
    final dayText = past
        ? l.dueWasDate(date)
        : dayKey(day) == dayKey(today)
            ? l.dueToday
            : dayKey(day) == dayKey(DateTime(today.year, today.month, today.day + 1))
                ? l.dueTomorrow
                : l.dueOnDate(date);

    // Quien guía puede cambiar cualquier tarea desde donde la vea.
    final edit = app.activeIsHandler ? () => editTask(context, task: task) : null;

    return Card(
      child: ListTile(
        onTap: edit,
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        leading: task.imagePath.isEmpty
            ? null
            : InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => showTaskImage(context, path: task.imagePath, title: task.title),
                child: TaskImageView(
                  path: task.imagePath,
                  semanticLabel: l.imageViewLabel(task.title),
                  width: 56,
                  height: 56,
                ),
              ),
        title: Text(task.title,
            style: TextStyle(
                fontWeight: FontWeight.w800,
                decoration: done != null && !pending ? TextDecoration.lineThrough : null)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (task.description.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(task.description)),
            Wrap(spacing: 6, runSpacing: 4, children: [
            _Chip(tag, tone),
            _Chip(l.ptsPlus(task.points, unit), context.tones.yellow),
            if (showDay) _Chip(dayText, past && done == null ? context.tones.red : context.tones.peach),
            if (deadline != null && done == null && !past)
              _Chip(overdue ? l.taskOverdue(deadlineText) : l.taskUntil(deadlineText),
                  overdue ? context.tones.red : context.tones.peach),
            if (task.requiresPhoto && done == null) _Chip(l.tagPhoto, context.tones.mint),
            if (pending) _Chip(l.taskPendingApproval, context.tones.peach),
            if (missed) _Chip(l.taskMissed, context.tones.red),
            ]),
          ]),
        ),
        // Pendiente = círculo vacío con borde (se puede pulsar); hecha = círculo relleno; en revisión = reloj.
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (edit != null) IconButton(tooltip: l.edit, icon: const Icon(Icons.edit_outlined), onPressed: edit),
          if (proof != null)
            IconButton.filledTonal(
              tooltip: l.proofView,
              icon: Icon(pending ? Icons.hourglass_top_rounded : Icons.photo_rounded),
              onPressed: () => showProof(context, proof, task.title),
            )
          else if (done != null)
            SizedBox.square(
              dimension: 40,
              child: Center(
                child: pending
                    ? Icon(Icons.hourglass_top_rounded,
                        size: 28, color: context.tones.accentText, semanticLabel: l.taskPendingApproval)
                    : Icon(Icons.check_circle_rounded,
                        size: 32, color: context.scheme.primary, semanticLabel: l.taskDoneToast),
              ),
            )
          else if (!past)
            IconButton.outlined(
              tooltip: withCamera ? l.proofTake : l.markDone,
              style: IconButton.styleFrom(
                foregroundColor: context.tones.accentText,
                side: BorderSide(color: context.tones.accentText.withValues(alpha: 0.7), width: 2),
                fixedSize: const Size(40, 40),
              ),
              icon: Icon(withCamera ? Icons.photo_camera_rounded : Icons.check_rounded),
              onPressed: () {
                if (withCamera) {
                  sendProof(context, task, day);
                  return;
                }
                final err = app.completeTask(task, day: day);
                if (err != null) {
                  context.showError(err);
                } else {
                  final c = task.completionOn(day);
                  toast(context, task.needsReview ? l.taskPendingApproval : l.taskDoneToast,
                      actionLabel: l.undo, onAction: c == null ? null : () => app.undoCompletion(task, c));
                }
              },
            ),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.tone);
  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: TextStyle(color: tone.fg, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}
