import 'package:flutter/widgets.dart';

import '../Models/member.dart';
import '../Services/auth_service.dart';
import '../Services/dynamics_service.dart';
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


const List<String> domTitleIds = ['master', 'mistress', 'dominant', 'dominatrix', 'daddy', 'mommy'];
const List<String> petKindIds = ['puppy', 'bunny', 'kitty'];

/// Traduce un título conocido; si es texto propio lo devuelve tal cual.
String titleLabel(AppLocalizations l, String id) => switch (id) {
      'master' => l.titleMaster,
      'mistress' => l.titleMistress,
      'dominant' => l.titleDominant,
      'dominatrix' => l.titleDominatrix,
      'daddy' => l.titleDaddy,
      'mommy' => l.titleMommy,
      'sub' => l.roleSub,
      'puppy' => l.petPuppy,
      'bunny' => l.petBunny,
      'kitty' => l.petKitty,
      _ => id,
    };

/// Cómo se presenta una persona: su título (Master, Puppy, Sub…) o, si no hay, su rol.
String memberTitle(AppLocalizations l, Member m) {
  if (m.role == MemberRole.handler && m.title.isNotEmpty) return titleLabel(l, m.title);
  if (m.species.isNotEmpty) return titleLabel(l, m.species);
  if (m.title.isNotEmpty) return titleLabel(l, m.title);
  return switch (m.role) {
    MemberRole.handler => l.roleHandler,
    MemberRole.pet => l.roleSub,
    MemberRole.switcher => l.roleSwitch,
    MemberRole.other => l.roleOther,
  };
}

/// Ideas de partida para premios y consecuencias (textos traducidos).
List<String> rewardTips(AppLocalizations l) => [
      l.tipReward01, l.tipReward02, l.tipReward03, l.tipReward04, l.tipReward05,
      l.tipReward06, l.tipReward07, l.tipReward08, l.tipReward09, l.tipReward10,
    ];

List<String> consequenceTips(AppLocalizations l) => [
      l.tipCons01, l.tipCons02, l.tipCons03, l.tipCons04, l.tipCons05,
      l.tipCons06, l.tipCons07, l.tipCons08, l.tipCons09, l.tipCons10,
    ];

const List<String> gearTypeIds = ['collar', 'leash', 'ears', 'tail', 'mask', 'bed', 'toy', 'bowl', 'other'];

String gearTypeLabel(AppLocalizations l, String id) => switch (id) {
      'collar' => l.gtCollar,
      'leash' => l.gtLeash,
      'ears' => l.gtEars,
      'tail' => l.gtTail,
      'mask' => l.gtMask,
      'bed' => l.gtBed,
      'toy' => l.gtToy,
      'bowl' => l.gtBowl,
      'other' || 'Otro' => l.gtOther,
      _ => id,
    };

String dynamicsFailureText(AppLocalizations l, DynamicsFailure f) => switch (f) {
      DynamicsFailure.invalidInvite => l.errInviteInvalid,
      DynamicsFailure.network => l.errNetwork,
      DynamicsFailure.unknown => l.errUnknown,
    };

String authFailureText(AppLocalizations l, AuthFailure f) => switch (f) {
      AuthFailure.invalidCredentials => l.errInvalidCredentials,
      AuthFailure.emailNotConfirmed => l.errEmailNotConfirmed,
      AuthFailure.weakPassword => l.errWeakPassword,
      AuthFailure.alreadyRegistered => l.errAlreadyRegistered,
      AuthFailure.network => l.errNetwork,
      AuthFailure.unknown => l.errUnknown,
    };
