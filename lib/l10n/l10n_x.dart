import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
}

/// Nombre traducido de una categoría de tarea o comando; si no existe, el propio texto.
String categoryLabel(AppLocalizations l, String id) => switch (id) {
      'routine' => l.catRoutine,
      'training' => l.catTraining,
      'obedience' => l.catObedience,
      'care' => l.catCare,
      'play' => l.catPlay,
      'social' => l.catSocial,
      'wellbeing' => l.catWellbeing,
      'communication' => l.catCommunication,
      'other' || '' => l.catOther,
      _ => id,
    };

String commandCategoryLabel(AppLocalizations l, String id) => switch (id) {
      'basic' => l.cmdCatBasic,
      'obedience' => l.cmdCatObedience,
      'tricks' => l.cmdCatTricks,
      'protocol' => l.cmdCatProtocol,
      'play' => l.cmdCatPlay,
      'home' => l.cmdCatHome,
      _ => id,
    };

String weekdayLetter(AppLocalizations l, int weekday) => switch (weekday) {
      1 => l.wd1,
      2 => l.wd2,
      3 => l.wd3,
      4 => l.wd4,
      5 => l.wd5,
      6 => l.wd6,
      _ => l.wd7,
    };

