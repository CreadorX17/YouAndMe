import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Controllers/app_controller.dart';
import '../Models/member.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';
import 'form_sheet.dart';

extension AppScope on BuildContext {
  AppController get app => watch<AppController>();
  AppController get appRead => read<AppController>();

  /// Nombre de la moneda (personalizable en Ajustes).
  String get unit {
    final c = read<AppController>();
    return c.settings.terms['points'] ?? l.pointsAbbr;
  }

  /// Muestra el motivo de un bloqueo traducido.
  void showError(ActionError e) => toast(this, actionErrorText(l, e));
}

String actionErrorText(AppLocalizations l, ActionError e) => switch (e) {
      ActionError.pausedRed => l.errPausedRed,
      ActionError.pausedYellow => l.errPausedYellow,
      ActionError.insufficient => l.errInsufficient,
      ActionError.notAllowed => l.errNotAllowed,
      ActionError.notAgreed => l.errNotAgreed,
    };

String ptsPlus(AppLocalizations l, int n, String unit) => l.ptsPlus(n, unit);

extension FocusMember on AppController {
  /// La persona sub a la que sigue quien guía (nunca uno mismo); null si no se guía a nadie.
  Member? get watchedSub {
    if (!activeIsHandler) return null;
    final subs = petLike.where((m) => m.id != activeMember?.id).toList();
    if (subs.isEmpty) return null;
    return subs.firstWhere((m) => m.id == focusPetId, orElse: () => subs.first);
  }

  /// A quién se muestran los puntos: la persona activa si es mascota; si no, la mascota elegida o la primera.
  Member? get focusPet {
    final a = activeMember;
    if (a != null && a.isPetLike) return a;
    final pets = petLike;
    if (pets.isEmpty) return a;
    return pets.firstWhere((m) => m.id == focusPetId, orElse: () => pets.first);
  }
}
