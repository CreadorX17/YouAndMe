import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'YouAndMe'**
  String get appName;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @continueLabel.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueLabel;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @yes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get yes;

  /// No description provided for @none.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get none;

  /// No description provided for @missingField.
  ///
  /// In es, this message translates to:
  /// **'Falta: {field}'**
  String missingField(String field);

  /// No description provided for @copied.
  ///
  /// In es, this message translates to:
  /// **'Copiado al portapapeles'**
  String get copied;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navTasks.
  ///
  /// In es, this message translates to:
  /// **'Tareas'**
  String get navTasks;

  /// No description provided for @navTrain.
  ///
  /// In es, this message translates to:
  /// **'Entrenar'**
  String get navTrain;

  /// No description provided for @navMore.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get navMore;

  /// No description provided for @navSectionMain.
  ///
  /// In es, this message translates to:
  /// **'Principal'**
  String get navSectionMain;

  /// No description provided for @navSectionModules.
  ///
  /// In es, this message translates to:
  /// **'Módulos'**
  String get navSectionModules;

  /// No description provided for @navSectionAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get navSectionAccount;

  /// No description provided for @pointsName.
  ///
  /// In es, this message translates to:
  /// **'Good puppy points'**
  String get pointsName;

  /// No description provided for @pointsAbbr.
  ///
  /// In es, this message translates to:
  /// **'GPP'**
  String get pointsAbbr;

  /// No description provided for @ptsPlus.
  ///
  /// In es, this message translates to:
  /// **'+{n} {unit}'**
  String ptsPlus(int n, String unit);

  /// No description provided for @ptsMinus.
  ///
  /// In es, this message translates to:
  /// **'−{n} {unit}'**
  String ptsMinus(int n, String unit);

  /// No description provided for @ptsAmount.
  ///
  /// In es, this message translates to:
  /// **'{n} {unit}'**
  String ptsAmount(int n, String unit);

  /// No description provided for @semPoints.
  ///
  /// In es, this message translates to:
  /// **'{n} {name}'**
  String semPoints(String n, String name);

  /// No description provided for @roleHandler.
  ///
  /// In es, this message translates to:
  /// **'Handler'**
  String get roleHandler;

  /// No description provided for @rolePet.
  ///
  /// In es, this message translates to:
  /// **'Pup'**
  String get rolePet;

  /// No description provided for @roleSwitch.
  ///
  /// In es, this message translates to:
  /// **'Switch'**
  String get roleSwitch;

  /// No description provided for @roleOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get roleOther;

  /// No description provided for @errPausedRed.
  ///
  /// In es, this message translates to:
  /// **'La dinámica está en pausa roja. Primero, cuidaros.'**
  String get errPausedRed;

  /// No description provided for @errPausedYellow.
  ///
  /// In es, this message translates to:
  /// **'La dinámica está en pausa amarilla. Hablad antes de continuar.'**
  String get errPausedYellow;

  /// No description provided for @errInsufficient.
  ///
  /// In es, this message translates to:
  /// **'No alcanzan los puntos.'**
  String get errInsufficient;

  /// No description provided for @errNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'Esta acción corresponde a quien guía.'**
  String get errNotAllowed;

  /// No description provided for @trafficLight.
  ///
  /// In es, this message translates to:
  /// **'Semáforo'**
  String get trafficLight;

  /// No description provided for @lightGreen.
  ///
  /// In es, this message translates to:
  /// **'Verde · todo bien'**
  String get lightGreen;

  /// No description provided for @lightYellow.
  ///
  /// In es, this message translates to:
  /// **'Amarillo · bajemos el ritmo'**
  String get lightYellow;

  /// No description provided for @lightRed.
  ///
  /// In es, this message translates to:
  /// **'Rojo · paramos todo'**
  String get lightRed;

  /// No description provided for @lightYellowDesc.
  ///
  /// In es, this message translates to:
  /// **'Se detienen correcciones y descuentos.'**
  String get lightYellowDesc;

  /// No description provided for @lightRedDesc.
  ///
  /// In es, this message translates to:
  /// **'Se pausan tareas, canjes y entrenamiento. Primero, el cuidado.'**
  String get lightRedDesc;

  /// No description provided for @pauseBannerYellow.
  ///
  /// In es, this message translates to:
  /// **'Pausa amarilla de {name}'**
  String pauseBannerYellow(String name);

  /// No description provided for @pauseBannerRed.
  ///
  /// In es, this message translates to:
  /// **'Pausa roja de {name}'**
  String pauseBannerRed(String name);

  /// No description provided for @resume.
  ///
  /// In es, this message translates to:
  /// **'Reanudar'**
  String get resume;

  /// No description provided for @resumeConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Reanudar?'**
  String get resumeConfirmTitle;

  /// No description provided for @resumeConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Reanudad solo si ambos estáis bien y lo habéis hablado.'**
  String get resumeConfirmBody;

  /// No description provided for @safetyNote.
  ///
  /// In es, this message translates to:
  /// **'La palabra de seguridad en la app no sustituye la que acordáis para cuando no hay teléfono a mano.'**
  String get safetyNote;

  /// No description provided for @safewordRed.
  ///
  /// In es, this message translates to:
  /// **'Palabra roja'**
  String get safewordRed;

  /// No description provided for @safewordYellow.
  ///
  /// In es, this message translates to:
  /// **'Palabra amarilla'**
  String get safewordYellow;

  /// No description provided for @safewordRedDefault.
  ///
  /// In es, this message translates to:
  /// **'Rojo'**
  String get safewordRedDefault;

  /// No description provided for @safewordYellowDefault.
  ///
  /// In es, this message translates to:
  /// **'Amarillo'**
  String get safewordYellowDefault;

  /// No description provided for @setupTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenide a YouAndMe'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Un espacio privado para vuestra dinámica. Primero cuéntanos sobre ti.'**
  String get setupSubtitle;

  /// No description provided for @setupDynamicName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de vuestra dinámica'**
  String get setupDynamicName;

  /// No description provided for @setupDynamicHelp.
  ///
  /// In es, this message translates to:
  /// **'Un nombre para vuestro espacio compartido, por ejemplo \"Nuestra manada\".'**
  String get setupDynamicHelp;

  /// No description provided for @setupDynamicDefault.
  ///
  /// In es, this message translates to:
  /// **'Nuestra dinámica'**
  String get setupDynamicDefault;

  /// No description provided for @setupYou.
  ///
  /// In es, this message translates to:
  /// **'Tú'**
  String get setupYou;

  /// No description provided for @setupPartner.
  ///
  /// In es, this message translates to:
  /// **'Tu pareja'**
  String get setupPartner;

  /// No description provided for @setupName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get setupName;

  /// No description provided for @setupRole.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get setupRole;

  /// No description provided for @setupStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get setupStart;

  /// No description provided for @setupLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get setupLanguage;

  /// No description provided for @setupPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Puedes poner un PIN en Ajustes. Solo para mayores de 18 años.'**
  String get setupPrivacy;

  /// No description provided for @rewardFavTreat.
  ///
  /// In es, this message translates to:
  /// **'Premio favorito'**
  String get rewardFavTreat;

  /// No description provided for @rewardCuddle.
  ///
  /// In es, this message translates to:
  /// **'Mimos y rascado (10 min)'**
  String get rewardCuddle;

  /// No description provided for @rewardMovie.
  ///
  /// In es, this message translates to:
  /// **'Elegir la película'**
  String get rewardMovie;

  /// No description provided for @rewardPlayTime.
  ///
  /// In es, this message translates to:
  /// **'Hora extra de juego'**
  String get rewardPlayTime;

  /// No description provided for @rewardDinner.
  ///
  /// In es, this message translates to:
  /// **'Elegir la cena'**
  String get rewardDinner;

  /// No description provided for @homeGreeting.
  ///
  /// In es, this message translates to:
  /// **'Hola, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeDynamicFallback.
  ///
  /// In es, this message translates to:
  /// **'Nuestra dinámica'**
  String get homeDynamicFallback;

  /// No description provided for @homeRituals.
  ///
  /// In es, this message translates to:
  /// **'Obligatorias de hoy'**
  String get homeRituals;

  /// No description provided for @homeStreak.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{Racha de 1 día} other{Racha de {n} días}}'**
  String homeStreak(int n);

  /// No description provided for @homeLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {n}'**
  String homeLevel(int n);

  /// No description provided for @homeXp.
  ///
  /// In es, this message translates to:
  /// **'{xp} / {total} XP para el siguiente nivel'**
  String homeXp(int xp, int total);

  /// No description provided for @homeForToday.
  ///
  /// In es, this message translates to:
  /// **'Para hoy'**
  String get homeForToday;

  /// No description provided for @homeSeeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get homeSeeAll;

  /// No description provided for @homeNothingToday.
  ///
  /// In es, this message translates to:
  /// **'No hay tareas para hoy.'**
  String get homeNothingToday;

  /// No description provided for @homePendingReviews.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 por revisar} other{{n} por revisar}}'**
  String homePendingReviews(int n);

  /// No description provided for @homeProposals.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, =1{1 propuesta} other{{n} propuestas}}'**
  String homeProposals(int n);

  /// No description provided for @homeNoPets.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay nadie con rol de mascota.'**
  String get homeNoPets;

  /// No description provided for @homeBalanceOf.
  ///
  /// In es, this message translates to:
  /// **'Saldo de {name}'**
  String homeBalanceOf(String name);

  /// No description provided for @tasksTitle.
  ///
  /// In es, this message translates to:
  /// **'Tareas'**
  String get tasksTitle;

  /// No description provided for @tabToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get tabToday;

  /// No description provided for @tabAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get tabAll;

  /// No description provided for @tabReview.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get tabReview;

  /// No description provided for @sectionMandatory.
  ///
  /// In es, this message translates to:
  /// **'Obligatorias'**
  String get sectionMandatory;

  /// No description provided for @sectionExtra.
  ///
  /// In es, this message translates to:
  /// **'Extras (opcionales)'**
  String get sectionExtra;

  /// No description provided for @tagMandatoryPenalty.
  ///
  /// In es, this message translates to:
  /// **'Obligatoria · −{n} si no se cumple'**
  String tagMandatoryPenalty(int n);

  /// No description provided for @tagMandatory.
  ///
  /// In es, this message translates to:
  /// **'Obligatoria'**
  String get tagMandatory;

  /// No description provided for @tagExtraBonus.
  ///
  /// In es, this message translates to:
  /// **'Extra · bonus'**
  String get tagExtraBonus;

  /// No description provided for @tagProposed.
  ///
  /// In es, this message translates to:
  /// **'Propuesta'**
  String get tagProposed;

  /// No description provided for @markDone.
  ///
  /// In es, this message translates to:
  /// **'Marcar como hecha'**
  String get markDone;

  /// No description provided for @taskDoneToast.
  ///
  /// In es, this message translates to:
  /// **'¡Hecha!'**
  String get taskDoneToast;

  /// No description provided for @taskPendingApproval.
  ///
  /// In es, this message translates to:
  /// **'Enviada: espera la revisión'**
  String get taskPendingApproval;

  /// No description provided for @taskMissed.
  ///
  /// In es, this message translates to:
  /// **'No cumplida'**
  String get taskMissed;

  /// No description provided for @newTask.
  ///
  /// In es, this message translates to:
  /// **'Nueva tarea'**
  String get newTask;

  /// No description provided for @proposeTask.
  ///
  /// In es, this message translates to:
  /// **'Proponer tarea'**
  String get proposeTask;

  /// No description provided for @editTask.
  ///
  /// In es, this message translates to:
  /// **'Editar tarea'**
  String get editTask;

  /// No description provided for @taskTitleField.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get taskTitleField;

  /// No description provided for @taskDescriptionField.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get taskDescriptionField;

  /// No description provided for @taskCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get taskCategory;

  /// No description provided for @taskAssignee.
  ///
  /// In es, this message translates to:
  /// **'Asignada a'**
  String get taskAssignee;

  /// No description provided for @taskKind.
  ///
  /// In es, this message translates to:
  /// **'Tipo de tarea'**
  String get taskKind;

  /// No description provided for @kindMandatory.
  ///
  /// In es, this message translates to:
  /// **'Obligatoria'**
  String get kindMandatory;

  /// No description provided for @kindExtra.
  ///
  /// In es, this message translates to:
  /// **'Extra (opcional)'**
  String get kindExtra;

  /// No description provided for @taskRepeat.
  ///
  /// In es, this message translates to:
  /// **'Repetición'**
  String get taskRepeat;

  /// No description provided for @taskImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get taskImage;

  /// No description provided for @imageFromGallery.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get imageFromGallery;

  /// No description provided for @imageFromCamera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get imageFromCamera;

  /// No description provided for @imageRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar imagen'**
  String get imageRemove;

  /// No description provided for @imageLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la imagen. Toca para reintentar.'**
  String get imageLoadError;

  /// No description provided for @imageViewLabel.
  ///
  /// In es, this message translates to:
  /// **'Imagen de {title}'**
  String imageViewLabel(String title);

  /// No description provided for @imageUploading.
  ///
  /// In es, this message translates to:
  /// **'Subiendo imagen…'**
  String get imageUploading;

  /// No description provided for @imageErrorTooBig.
  ///
  /// In es, this message translates to:
  /// **'La imagen pesa más de 3 MB. Elige una más pequeña.'**
  String get imageErrorTooBig;

  /// No description provided for @imageErrorOffline.
  ///
  /// In es, this message translates to:
  /// **'No se pudo subir la imagen. Revisa la conexión y vuelve a editar la tarea; lo demás se guardó.'**
  String get imageErrorOffline;

  /// No description provided for @imageErrorDenied.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para subir imágenes en esta dinámica.'**
  String get imageErrorDenied;

  /// No description provided for @imagePickError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir esa imagen. Prueba con otra.'**
  String get imagePickError;

  /// No description provided for @repOnce.
  ///
  /// In es, this message translates to:
  /// **'Una vez'**
  String get repOnce;

  /// No description provided for @repDaily.
  ///
  /// In es, this message translates to:
  /// **'Cada día'**
  String get repDaily;

  /// No description provided for @repWeekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get repWeekly;

  /// No description provided for @repMonthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get repMonthly;

  /// No description provided for @taskMonthDay.
  ///
  /// In es, this message translates to:
  /// **'Día del mes'**
  String get taskMonthDay;

  /// No description provided for @taskDueDay.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get taskDueDay;

  /// No description provided for @taskWeekdays.
  ///
  /// In es, this message translates to:
  /// **'Días'**
  String get taskWeekdays;

  /// No description provided for @taskPointsField.
  ///
  /// In es, this message translates to:
  /// **'Puntos al cumplirla (bonus si es extra)'**
  String get taskPointsField;

  /// No description provided for @taskPenaltyField.
  ///
  /// In es, this message translates to:
  /// **'Si no se cumple (solo obligatorias)'**
  String get taskPenaltyField;

  /// No description provided for @taskRequiresApproval.
  ///
  /// In es, this message translates to:
  /// **'Requiere aprobación'**
  String get taskRequiresApproval;

  /// No description provided for @taskRequiresApprovalHint.
  ///
  /// In es, this message translates to:
  /// **'Quien guía revisa antes de dar los puntos'**
  String get taskRequiresApprovalHint;

  /// No description provided for @taskPenaltyNote.
  ///
  /// In es, this message translates to:
  /// **'Se avisa antes de aceptar la tarea. No se aplica con el semáforo en amarillo o rojo.'**
  String get taskPenaltyNote;

  /// No description provided for @taskProposeNote.
  ///
  /// In es, this message translates to:
  /// **'Tu propuesta llega a quien guía, que fija los puntos y el descuento.'**
  String get taskProposeNote;

  /// No description provided for @taskSaved.
  ///
  /// In es, this message translates to:
  /// **'Tarea guardada'**
  String get taskSaved;

  /// No description provided for @taskProposedToast.
  ///
  /// In es, this message translates to:
  /// **'Propuesta enviada'**
  String get taskProposedToast;

  /// No description provided for @accept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get reject;

  /// No description provided for @approve.
  ///
  /// In es, this message translates to:
  /// **'Aprobar'**
  String get approve;

  /// No description provided for @requestRedo.
  ///
  /// In es, this message translates to:
  /// **'Pedir repetir'**
  String get requestRedo;

  /// No description provided for @forgive.
  ///
  /// In es, this message translates to:
  /// **'Perdonar'**
  String get forgive;

  /// No description provided for @proposalFrom.
  ///
  /// In es, this message translates to:
  /// **'Propuesta de {name}'**
  String proposalFrom(String name);

  /// No description provided for @reviewFrom.
  ///
  /// In es, this message translates to:
  /// **'{name} envió esta tarea'**
  String reviewFrom(String name);

  /// No description provided for @tabProposals.
  ///
  /// In es, this message translates to:
  /// **'Propuestas'**
  String get tabProposals;

  /// No description provided for @tasksEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tareas. Quien guía puede crear la primera.'**
  String get tasksEmptyHint;

  /// No description provided for @tasksEmptyPet.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tareas. Puedes proponer una.'**
  String get tasksEmptyPet;

  /// No description provided for @recentMissed.
  ///
  /// In es, this message translates to:
  /// **'Descuentos recientes'**
  String get recentMissed;

  /// No description provided for @catRoutine.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get catRoutine;

  /// No description provided for @catTraining.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get catTraining;

  /// No description provided for @catObedience.
  ///
  /// In es, this message translates to:
  /// **'Obediencia'**
  String get catObedience;

  /// No description provided for @catCare.
  ///
  /// In es, this message translates to:
  /// **'Cuidado'**
  String get catCare;

  /// No description provided for @catPlay.
  ///
  /// In es, this message translates to:
  /// **'Juego'**
  String get catPlay;

  /// No description provided for @catSocial.
  ///
  /// In es, this message translates to:
  /// **'Socialización'**
  String get catSocial;

  /// No description provided for @catWellbeing.
  ///
  /// In es, this message translates to:
  /// **'Bienestar'**
  String get catWellbeing;

  /// No description provided for @catCommunication.
  ///
  /// In es, this message translates to:
  /// **'Comunicación'**
  String get catCommunication;

  /// No description provided for @catOther.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get catOther;

  /// No description provided for @wd1.
  ///
  /// In es, this message translates to:
  /// **'L'**
  String get wd1;

  /// No description provided for @wd2.
  ///
  /// In es, this message translates to:
  /// **'M'**
  String get wd2;

  /// No description provided for @wd3.
  ///
  /// In es, this message translates to:
  /// **'X'**
  String get wd3;

  /// No description provided for @wd4.
  ///
  /// In es, this message translates to:
  /// **'J'**
  String get wd4;

  /// No description provided for @wd5.
  ///
  /// In es, this message translates to:
  /// **'V'**
  String get wd5;

  /// No description provided for @wd6.
  ///
  /// In es, this message translates to:
  /// **'S'**
  String get wd6;

  /// No description provided for @wd7.
  ///
  /// In es, this message translates to:
  /// **'D'**
  String get wd7;

  /// No description provided for @trainTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get trainTitle;

  /// No description provided for @newCommand.
  ///
  /// In es, this message translates to:
  /// **'Nuevo comando'**
  String get newCommand;

  /// No description provided for @cmdName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get cmdName;

  /// No description provided for @cmdCue.
  ///
  /// In es, this message translates to:
  /// **'Señal o palabra'**
  String get cmdCue;

  /// No description provided for @cmdPoints.
  ///
  /// In es, this message translates to:
  /// **'Puntos por cada logro'**
  String get cmdPoints;

  /// No description provided for @cmdCategory.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get cmdCategory;

  /// No description provided for @resultFail.
  ///
  /// In es, this message translates to:
  /// **'Falló'**
  String get resultFail;

  /// No description provided for @resultPartial.
  ///
  /// In es, this message translates to:
  /// **'A medias'**
  String get resultPartial;

  /// No description provided for @resultSuccess.
  ///
  /// In es, this message translates to:
  /// **'¡Logrado!'**
  String get resultSuccess;

  /// No description provided for @mastery0.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get mastery0;

  /// No description provided for @mastery1.
  ///
  /// In es, this message translates to:
  /// **'Aprendiz'**
  String get mastery1;

  /// No description provided for @mastery2.
  ///
  /// In es, this message translates to:
  /// **'En progreso'**
  String get mastery2;

  /// No description provided for @mastery3.
  ///
  /// In es, this message translates to:
  /// **'Competente'**
  String get mastery3;

  /// No description provided for @mastery4.
  ///
  /// In es, this message translates to:
  /// **'Experto'**
  String get mastery4;

  /// No description provided for @trainLogged.
  ///
  /// In es, this message translates to:
  /// **'Intento registrado'**
  String get trainLogged;

  /// No description provided for @trainEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay comandos. Quien guía puede añadir el primero.'**
  String get trainEmpty;

  /// No description provided for @trainNoPets.
  ///
  /// In es, this message translates to:
  /// **'Primero añade a alguien con rol de mascota.'**
  String get trainNoPets;

  /// No description provided for @cmdCatBasic.
  ///
  /// In es, this message translates to:
  /// **'Básico'**
  String get cmdCatBasic;

  /// No description provided for @cmdCatObedience.
  ///
  /// In es, this message translates to:
  /// **'Obediencia'**
  String get cmdCatObedience;

  /// No description provided for @cmdCatTricks.
  ///
  /// In es, this message translates to:
  /// **'Trucos'**
  String get cmdCatTricks;

  /// No description provided for @cmdCatProtocol.
  ///
  /// In es, this message translates to:
  /// **'Protocolo'**
  String get cmdCatProtocol;

  /// No description provided for @cmdCatPlay.
  ///
  /// In es, this message translates to:
  /// **'Juego'**
  String get cmdCatPlay;

  /// No description provided for @cmdCatHome.
  ///
  /// In es, this message translates to:
  /// **'Casa'**
  String get cmdCatHome;

  /// No description provided for @lastAttempts.
  ///
  /// In es, this message translates to:
  /// **'Últimos intentos: {n}'**
  String lastAttempts(int n);

  /// No description provided for @rewardsTitle.
  ///
  /// In es, this message translates to:
  /// **'Premios'**
  String get rewardsTitle;

  /// No description provided for @tabRewards.
  ///
  /// In es, this message translates to:
  /// **'Premios'**
  String get tabRewards;

  /// No description provided for @tabLedger.
  ///
  /// In es, this message translates to:
  /// **'Libro'**
  String get tabLedger;

  /// No description provided for @redeem.
  ///
  /// In es, this message translates to:
  /// **'Canjear'**
  String get redeem;

  /// No description provided for @redeemedToast.
  ///
  /// In es, this message translates to:
  /// **'Canjeado: {title}'**
  String redeemedToast(String title);

  /// No description provided for @missingPoints.
  ///
  /// In es, this message translates to:
  /// **'Faltan {n}'**
  String missingPoints(int n);

  /// No description provided for @newReward.
  ///
  /// In es, this message translates to:
  /// **'Nuevo premio'**
  String get newReward;

  /// No description provided for @rewardTitleField.
  ///
  /// In es, this message translates to:
  /// **'Premio'**
  String get rewardTitleField;

  /// No description provided for @rewardCostField.
  ///
  /// In es, this message translates to:
  /// **'Coste'**
  String get rewardCostField;

  /// No description provided for @ledgerEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay movimientos.'**
  String get ledgerEmpty;

  /// No description provided for @rewardsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay premios. Quien guía puede crearlos.'**
  String get rewardsEmpty;

  /// No description provided for @kindTask.
  ///
  /// In es, this message translates to:
  /// **'Tarea'**
  String get kindTask;

  /// No description provided for @kindExtraLedger.
  ///
  /// In es, this message translates to:
  /// **'Extra'**
  String get kindExtraLedger;

  /// No description provided for @kindTraining.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get kindTraining;

  /// No description provided for @kindPenalty.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get kindPenalty;

  /// No description provided for @kindRedeem.
  ///
  /// In es, this message translates to:
  /// **'Canje'**
  String get kindRedeem;

  /// No description provided for @kindManual.
  ///
  /// In es, this message translates to:
  /// **'Ajuste'**
  String get kindManual;

  /// No description provided for @adjustPoints.
  ///
  /// In es, this message translates to:
  /// **'Ajustar puntos'**
  String get adjustPoints;

  /// No description provided for @adjustAction.
  ///
  /// In es, this message translates to:
  /// **'Acción'**
  String get adjustAction;

  /// No description provided for @adjustAdd.
  ///
  /// In es, this message translates to:
  /// **'Subir puntos'**
  String get adjustAdd;

  /// No description provided for @adjustRemove.
  ///
  /// In es, this message translates to:
  /// **'Bajar puntos'**
  String get adjustRemove;

  /// No description provided for @adjustAmount.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get adjustAmount;

  /// No description provided for @adjustReason.
  ///
  /// In es, this message translates to:
  /// **'Motivo (opcional)'**
  String get adjustReason;

  /// No description provided for @summaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get summaryTitle;

  /// No description provided for @periodWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get periodMonth;

  /// No description provided for @periodAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get periodAll;

  /// No description provided for @kpiBalance.
  ///
  /// In es, this message translates to:
  /// **'Saldo'**
  String get kpiBalance;

  /// No description provided for @kpiEarned.
  ///
  /// In es, this message translates to:
  /// **'Ganados'**
  String get kpiEarned;

  /// No description provided for @kpiPenalized.
  ///
  /// In es, this message translates to:
  /// **'Descontados'**
  String get kpiPenalized;

  /// No description provided for @kpiExtras.
  ///
  /// In es, this message translates to:
  /// **'Extras'**
  String get kpiExtras;

  /// No description provided for @kpiExtrasValue.
  ///
  /// In es, this message translates to:
  /// **'{done} de {offered}'**
  String kpiExtrasValue(int done, int offered);

  /// No description provided for @chartBalance.
  ///
  /// In es, this message translates to:
  /// **'Saldo en el tiempo'**
  String get chartBalance;

  /// No description provided for @chartCompliance.
  ///
  /// In es, this message translates to:
  /// **'Cumplimiento de obligatorias'**
  String get chartCompliance;

  /// No description provided for @chartCategories.
  ///
  /// In es, this message translates to:
  /// **'Dónde se ganan los puntos'**
  String get chartCategories;

  /// No description provided for @chartMoodCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario de ánimo'**
  String get chartMoodCalendar;

  /// No description provided for @moodNoCheckin.
  ///
  /// In es, this message translates to:
  /// **'Sin check-in'**
  String get moodNoCheckin;

  /// No description provided for @moodDayLabel.
  ///
  /// In es, this message translates to:
  /// **'{day}: {mood}'**
  String moodDayLabel(String day, String mood);

  /// No description provided for @chartObligExtras.
  ///
  /// In es, this message translates to:
  /// **'Obligatorias y extras'**
  String get chartObligExtras;

  /// No description provided for @chartTopCommands.
  ///
  /// In es, this message translates to:
  /// **'Comandos'**
  String get chartTopCommands;

  /// No description provided for @semBalanceChart.
  ///
  /// In es, this message translates to:
  /// **'Gráfico de líneas: saldo de {name}, de {from} a {to} puntos'**
  String semBalanceChart(String name, int from, int to);

  /// No description provided for @semBarsChart.
  ///
  /// In es, this message translates to:
  /// **'Barras: porcentaje de obligatorias cumplidas por día'**
  String get semBarsChart;

  /// No description provided for @semDonutChart.
  ///
  /// In es, this message translates to:
  /// **'Anillo: reparto de puntos por categoría'**
  String get semDonutChart;

  /// No description provided for @summaryNoData.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay datos suficientes.'**
  String get summaryNoData;

  /// No description provided for @doneOfTotal.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total}'**
  String doneOfTotal(int done, int total);

  /// No description provided for @summaryWho.
  ///
  /// In es, this message translates to:
  /// **'Resumen de {name}'**
  String summaryWho(String name);

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes y seguridad'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @langSystem.
  ///
  /// In es, this message translates to:
  /// **'Del dispositivo'**
  String get langSystem;

  /// No description provided for @langEs.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get langEs;

  /// No description provided for @langEn.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @appearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get appearance;

  /// No description provided for @paletteTitle.
  ///
  /// In es, this message translates to:
  /// **'Paleta (cambia botones, estrellas y gráficas)'**
  String get paletteTitle;

  /// No description provided for @palette_lavender.
  ///
  /// In es, this message translates to:
  /// **'Lavanda'**
  String get palette_lavender;

  /// No description provided for @palette_rose.
  ///
  /// In es, this message translates to:
  /// **'Rosa'**
  String get palette_rose;

  /// No description provided for @palette_mint.
  ///
  /// In es, this message translates to:
  /// **'Menta'**
  String get palette_mint;

  /// No description provided for @palette_peach.
  ///
  /// In es, this message translates to:
  /// **'Durazno'**
  String get palette_peach;

  /// No description provided for @palette_sky.
  ///
  /// In es, this message translates to:
  /// **'Cielo'**
  String get palette_sky;

  /// No description provided for @palette_butter.
  ///
  /// In es, this message translates to:
  /// **'Mantequilla'**
  String get palette_butter;

  /// No description provided for @themeMode.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @security.
  ///
  /// In es, this message translates to:
  /// **'Privacidad'**
  String get security;

  /// No description provided for @biometricTitle.
  ///
  /// In es, this message translates to:
  /// **'Pedir huella o rostro al abrir'**
  String get biometricTitle;

  /// No description provided for @biometricHint.
  ///
  /// In es, this message translates to:
  /// **'También al volver a la app.'**
  String get biometricHint;

  /// No description provided for @biometricReason.
  ///
  /// In es, this message translates to:
  /// **'Desbloquea YouAndMe'**
  String get biometricReason;

  /// No description provided for @biometricButton.
  ///
  /// In es, this message translates to:
  /// **'Usar huella o rostro'**
  String get biometricButton;

  /// No description provided for @biometricNotSet.
  ///
  /// In es, this message translates to:
  /// **'Primero registra una huella o rostro en los ajustes del móvil.'**
  String get biometricNotSet;

  /// No description provided for @lockTitle.
  ///
  /// In es, this message translates to:
  /// **'YouAndMe está bloqueada'**
  String get lockTitle;

  /// No description provided for @keysTitle.
  ///
  /// In es, this message translates to:
  /// **'Verificar claves'**
  String get keysTitle;

  /// No description provided for @keysTileHint.
  ///
  /// In es, this message translates to:
  /// **'Comprueba que las fotos van al móvil de tu pareja.'**
  String get keysTileHint;

  /// No description provided for @keysHint.
  ///
  /// In es, this message translates to:
  /// **'Con los dos móviles juntos, compara: el código de «Este móvil» en uno debe ser igual al que el otro muestra para él.'**
  String get keysHint;

  /// No description provided for @keysThisPhone.
  ///
  /// In es, this message translates to:
  /// **'Este móvil'**
  String get keysThisPhone;

  /// No description provided for @keysMyOther.
  ///
  /// In es, this message translates to:
  /// **'Otro dispositivo tuyo'**
  String get keysMyOther;

  /// No description provided for @keysOf.
  ///
  /// In es, this message translates to:
  /// **'Dispositivo de {name}'**
  String keysOf(String name);

  /// No description provided for @keysNone.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay otros dispositivos. Tu pareja tiene que abrir la app vinculada.'**
  String get keysNone;

  /// No description provided for @keysVerified.
  ///
  /// In es, this message translates to:
  /// **'Verificado'**
  String get keysVerified;

  /// No description provided for @keysUnverified.
  ///
  /// In es, this message translates to:
  /// **'Sin verificar'**
  String get keysUnverified;

  /// No description provided for @keysMatch.
  ///
  /// In es, this message translates to:
  /// **'El código coincide'**
  String get keysMatch;

  /// No description provided for @keysUnverify.
  ///
  /// In es, this message translates to:
  /// **'Quitar verificación'**
  String get keysUnverify;

  /// No description provided for @keysRemoveDevice.
  ///
  /// In es, this message translates to:
  /// **'Ya no lo uso'**
  String get keysRemoveDevice;

  /// No description provided for @keysWarning.
  ///
  /// In es, this message translates to:
  /// **'Ojo: la foto también irá a un dispositivo sin verificar. Revísalo en Ajustes → Verificar claves.'**
  String get keysWarning;

  /// No description provided for @checkinMine.
  ///
  /// In es, this message translates to:
  /// **'Míos'**
  String get checkinMine;

  /// No description provided for @checkinSharedNote.
  ///
  /// In es, this message translates to:
  /// **'Quien te guía puede ver tus check-ins.'**
  String get checkinSharedNote;

  /// No description provided for @checkinSubEmpty.
  ///
  /// In es, this message translates to:
  /// **'{name} todavía no ha hecho ningún check-in.'**
  String checkinSubEmpty(String name);

  /// No description provided for @homeSubMood.
  ///
  /// In es, this message translates to:
  /// **'Cómo está {name}'**
  String homeSubMood(String name);

  /// No description provided for @homeSeeCheckins.
  ///
  /// In es, this message translates to:
  /// **'Ver check-ins'**
  String get homeSeeCheckins;

  /// No description provided for @homeSeeStats.
  ///
  /// In es, this message translates to:
  /// **'Ver estadísticas'**
  String get homeSeeStats;

  /// No description provided for @widgetTasks.
  ///
  /// In es, this message translates to:
  /// **'Tareas'**
  String get widgetTasks;

  /// No description provided for @widgetNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get widgetNext;

  /// No description provided for @widgetCheckin.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo estás?'**
  String get widgetCheckin;

  /// No description provided for @widgetPoints.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get widgetPoints;

  /// No description provided for @widgetReward.
  ///
  /// In es, this message translates to:
  /// **'Premio'**
  String get widgetReward;

  /// No description provided for @widgetSubMood.
  ///
  /// In es, this message translates to:
  /// **'Tu sub'**
  String get widgetSubMood;

  /// No description provided for @widgetReview.
  ///
  /// In es, this message translates to:
  /// **'Por revisar'**
  String get widgetReview;

  /// No description provided for @widgetProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get widgetProgress;

  /// No description provided for @widgetCountdown.
  ///
  /// In es, this message translates to:
  /// **'Cuenta atrás'**
  String get widgetCountdown;

  /// No description provided for @widgetOpen.
  ///
  /// In es, this message translates to:
  /// **'Abre YouAndMe'**
  String get widgetOpen;

  /// No description provided for @widgetStale.
  ///
  /// In es, this message translates to:
  /// **'Abre la app para ver el día de hoy'**
  String get widgetStale;

  /// No description provided for @widgetPending.
  ///
  /// In es, this message translates to:
  /// **'Pendientes: {n}'**
  String widgetPending(int n);

  /// No description provided for @widgetAllDone.
  ///
  /// In es, this message translates to:
  /// **'Todo al día'**
  String get widgetAllDone;

  /// No description provided for @widgetNoTasks.
  ///
  /// In es, this message translates to:
  /// **'Sin tareas'**
  String get widgetNoTasks;

  /// No description provided for @widgetUntil.
  ///
  /// In es, this message translates to:
  /// **'Hasta las {time}'**
  String widgetUntil(String time);

  /// No description provided for @widgetNoDeadline.
  ///
  /// In es, this message translates to:
  /// **'Sin hora límite'**
  String get widgetNoDeadline;

  /// No description provided for @widgetLate.
  ///
  /// In es, this message translates to:
  /// **'Plazo vencido'**
  String get widgetLate;

  /// No description provided for @widgetNoRewards.
  ///
  /// In es, this message translates to:
  /// **'Sin premios todavía'**
  String get widgetNoRewards;

  /// No description provided for @widgetRewardReady.
  ///
  /// In es, this message translates to:
  /// **'Ya se puede canjear'**
  String get widgetRewardReady;

  /// No description provided for @widgetHandlerOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo para quien guía'**
  String get widgetHandlerOnly;

  /// No description provided for @widgetNoCheckin.
  ///
  /// In es, this message translates to:
  /// **'Sin check-ins todavía'**
  String get widgetNoCheckin;

  /// No description provided for @widgetNoEvents.
  ///
  /// In es, this message translates to:
  /// **'Nada en el calendario'**
  String get widgetNoEvents;

  /// No description provided for @widgetToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get widgetToday;

  /// No description provided for @widgetTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get widgetTomorrow;

  /// No description provided for @widgetInDays.
  ///
  /// In es, this message translates to:
  /// **'En %d días'**
  String get widgetInDays;

  /// No description provided for @widgetDetailsTitle.
  ///
  /// In es, this message translates to:
  /// **'Mostrar nombres y notas'**
  String get widgetDetailsTitle;

  /// No description provided for @widgetDetailsHint.
  ///
  /// In es, this message translates to:
  /// **'Se ven sin desbloquear la app.'**
  String get widgetDetailsHint;

  /// No description provided for @widgetSampleTask1.
  ///
  /// In es, this message translates to:
  /// **'Preparar el desayuno'**
  String get widgetSampleTask1;

  /// No description provided for @widgetSampleTask2.
  ///
  /// In es, this message translates to:
  /// **'Leer 20 minutos'**
  String get widgetSampleTask2;

  /// No description provided for @widgetSampleTask3.
  ///
  /// In es, this message translates to:
  /// **'Beber agua'**
  String get widgetSampleTask3;

  /// No description provided for @widgetSampleReward.
  ///
  /// In es, this message translates to:
  /// **'Noche de película'**
  String get widgetSampleReward;

  /// No description provided for @widgetSampleScene.
  ///
  /// In es, this message translates to:
  /// **'Cena especial'**
  String get widgetSampleScene;

  /// No description provided for @widgetTask.
  ///
  /// In es, this message translates to:
  /// **'Tarea'**
  String get widgetTask;

  /// No description provided for @widgetMore.
  ///
  /// In es, this message translates to:
  /// **'+{n} más'**
  String widgetMore(int n);

  /// No description provided for @widgetToLevel.
  ///
  /// In es, this message translates to:
  /// **'Faltan {n} para el nivel {level}'**
  String widgetToLevel(int n, int level);

  /// No description provided for @widgetEarnedToday.
  ///
  /// In es, this message translates to:
  /// **'+{n} hoy'**
  String widgetEarnedToday(int n);

  /// No description provided for @widgetMood1.
  ///
  /// In es, this message translates to:
  /// **'Muy mal'**
  String get widgetMood1;

  /// No description provided for @widgetMood2.
  ///
  /// In es, this message translates to:
  /// **'Mal'**
  String get widgetMood2;

  /// No description provided for @widgetMood3.
  ///
  /// In es, this message translates to:
  /// **'Regular'**
  String get widgetMood3;

  /// No description provided for @widgetMood4.
  ///
  /// In es, this message translates to:
  /// **'Bien'**
  String get widgetMood4;

  /// No description provided for @widgetMood5.
  ///
  /// In es, this message translates to:
  /// **'Muy bien'**
  String get widgetMood5;

  /// No description provided for @widgetMonths.
  ///
  /// In es, this message translates to:
  /// **'ENE,FEB,MAR,ABR,MAY,JUN,JUL,AGO,SEP,OCT,NOV,DIC'**
  String get widgetMonths;

  /// No description provided for @widgetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Widgets'**
  String get widgetsTitle;

  /// No description provided for @widgetAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir {name}'**
  String widgetAdd(String name);

  /// No description provided for @widgetAddByHand.
  ///
  /// In es, this message translates to:
  /// **'También puedes mantener pulsada la pantalla de inicio → Widgets → YouAndMe.'**
  String get widgetAddByHand;

  /// No description provided for @pinTitle.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo con PIN'**
  String get pinTitle;

  /// No description provided for @pinOn.
  ///
  /// In es, this message translates to:
  /// **'Activado'**
  String get pinOn;

  /// No description provided for @pinOff.
  ///
  /// In es, this message translates to:
  /// **'Desactivado'**
  String get pinOff;

  /// No description provided for @pinSetTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige un PIN de 4 a 6 números'**
  String get pinSetTitle;

  /// No description provided for @pinEnter.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu PIN'**
  String get pinEnter;

  /// No description provided for @pinWrong.
  ///
  /// In es, this message translates to:
  /// **'PIN incorrecto'**
  String get pinWrong;

  /// No description provided for @pinRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar PIN'**
  String get pinRemove;

  /// No description provided for @unlock.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear'**
  String get unlock;

  /// No description provided for @vocabulary.
  ///
  /// In es, this message translates to:
  /// **'Vocabulario propio'**
  String get vocabulary;

  /// No description provided for @vocabularyHint.
  ///
  /// In es, this message translates to:
  /// **'Cambia los nombres por los que uséis.'**
  String get vocabularyHint;

  /// No description provided for @dynamicNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la dinámica'**
  String get dynamicNameLabel;

  /// No description provided for @handlerLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del rol que guía'**
  String get handlerLabel;

  /// No description provided for @petLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del rol de mascota'**
  String get petLabel;

  /// No description provided for @pointsLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la moneda'**
  String get pointsLabel;

  /// No description provided for @data.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get data;

  /// No description provided for @exportData.
  ///
  /// In es, this message translates to:
  /// **'Copiar copia de seguridad'**
  String get exportData;

  /// No description provided for @exportHint.
  ///
  /// In es, this message translates to:
  /// **'Se copia sin tu PIN. Guárdala en un lugar privado.'**
  String get exportHint;

  /// No description provided for @activeProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil activo'**
  String get activeProfile;

  /// No description provided for @showingPet.
  ///
  /// In es, this message translates to:
  /// **'Mostrando a {name}'**
  String showingPet(String name);

  /// No description provided for @moreTitle.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get moreTitle;

  /// No description provided for @moreSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Todo lo de vuestra dinámica'**
  String get moreSubtitle;

  /// No description provided for @modSummary.
  ///
  /// In es, this message translates to:
  /// **'Resumen y gráficas'**
  String get modSummary;

  /// No description provided for @modRewards.
  ///
  /// In es, this message translates to:
  /// **'Premios'**
  String get modRewards;

  /// No description provided for @modSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes y seguridad'**
  String get modSettings;

  /// No description provided for @modRules.
  ///
  /// In es, this message translates to:
  /// **'Protocolos y contrato'**
  String get modRules;

  /// No description provided for @modConsent.
  ///
  /// In es, this message translates to:
  /// **'Consentimiento'**
  String get modConsent;

  /// No description provided for @modScenes.
  ///
  /// In es, this message translates to:
  /// **'Escenas'**
  String get modScenes;

  /// No description provided for @modDiary.
  ///
  /// In es, this message translates to:
  /// **'Diario'**
  String get modDiary;

  /// No description provided for @modCheckin.
  ///
  /// In es, this message translates to:
  /// **'Check-in'**
  String get modCheckin;

  /// No description provided for @modGear.
  ///
  /// In es, this message translates to:
  /// **'Accesorios'**
  String get modGear;

  /// No description provided for @modCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get modCalendar;

  /// No description provided for @modChat.
  ///
  /// In es, this message translates to:
  /// **'Chat y distancia'**
  String get modChat;

  /// No description provided for @modDynamic.
  ///
  /// In es, this message translates to:
  /// **'Nuestra dinámica'**
  String get modDynamic;

  /// No description provided for @modProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil de la mascota'**
  String get modProfile;

  /// No description provided for @comingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get comingSoon;

  /// No description provided for @comingSoonBody.
  ///
  /// In es, this message translates to:
  /// **'Esta sección llegará en una próxima fase.'**
  String get comingSoonBody;

  /// No description provided for @profilesTitle.
  ///
  /// In es, this message translates to:
  /// **'Personas y perfiles'**
  String get profilesTitle;

  /// No description provided for @addPerson.
  ///
  /// In es, this message translates to:
  /// **'Añadir persona'**
  String get addPerson;

  /// No description provided for @editPerson.
  ///
  /// In es, this message translates to:
  /// **'Editar persona'**
  String get editPerson;

  /// No description provided for @personName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get personName;

  /// No description provided for @personEmoji.
  ///
  /// In es, this message translates to:
  /// **'Emoji'**
  String get personEmoji;

  /// No description provided for @personRole.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get personRole;

  /// No description provided for @personPetName.
  ///
  /// In es, this message translates to:
  /// **'Nombre en el rol (ej. Rex)'**
  String get personPetName;

  /// No description provided for @personSpecies.
  ///
  /// In es, this message translates to:
  /// **'Especie (perro, gato, conejo, poni…)'**
  String get personSpecies;

  /// No description provided for @personPronouns.
  ///
  /// In es, this message translates to:
  /// **'Pronombres'**
  String get personPronouns;

  /// No description provided for @personAddress.
  ///
  /// In es, this message translates to:
  /// **'Cómo prefiere que le llamen'**
  String get personAddress;

  /// No description provided for @personTraits.
  ///
  /// In es, this message translates to:
  /// **'Personalidad'**
  String get personTraits;

  /// No description provided for @personTreats.
  ///
  /// In es, this message translates to:
  /// **'Gustos y premios'**
  String get personTreats;

  /// No description provided for @personAftercare.
  ///
  /// In es, this message translates to:
  /// **'Cuidados después de jugar'**
  String get personAftercare;

  /// No description provided for @personNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get personNotes;

  /// No description provided for @commaHint.
  ///
  /// In es, this message translates to:
  /// **'Separadas por comas'**
  String get commaHint;

  /// No description provided for @removePersonTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar a esta persona?'**
  String get removePersonTitle;

  /// No description provided for @removePersonBody.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán también sus puntos y su historial. No se puede deshacer.'**
  String get removePersonBody;

  /// No description provided for @needOnePerson.
  ///
  /// In es, this message translates to:
  /// **'Debe quedar al menos una persona.'**
  String get needOnePerson;

  /// No description provided for @diaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Diario'**
  String get diaryTitle;

  /// No description provided for @newEntry.
  ///
  /// In es, this message translates to:
  /// **'Nueva nota'**
  String get newEntry;

  /// No description provided for @editEntry.
  ///
  /// In es, this message translates to:
  /// **'Editar nota'**
  String get editEntry;

  /// No description provided for @entryTitleField.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get entryTitleField;

  /// No description provided for @entryTextField.
  ///
  /// In es, this message translates to:
  /// **'Qué quieres recordar'**
  String get entryTextField;

  /// No description provided for @entrySharedSwitch.
  ///
  /// In es, this message translates to:
  /// **'Compartir con las demás personas'**
  String get entrySharedSwitch;

  /// No description provided for @entrySharedHint.
  ///
  /// In es, this message translates to:
  /// **'Si no, solo la ves tú.'**
  String get entrySharedHint;

  /// No description provided for @tagPrivate.
  ///
  /// In es, this message translates to:
  /// **'Privada'**
  String get tagPrivate;

  /// No description provided for @tagShared.
  ///
  /// In es, this message translates to:
  /// **'Compartida'**
  String get tagShared;

  /// No description provided for @diaryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay notas.'**
  String get diaryEmpty;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar la nota?'**
  String get deleteEntryTitle;

  /// No description provided for @deleteItemTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String deleteItemTitle(String name);

  /// No description provided for @deleteItemBody.
  ///
  /// In es, this message translates to:
  /// **'No se puede deshacer.'**
  String get deleteItemBody;

  /// No description provided for @deleteThisTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esto?'**
  String get deleteThisTitle;

  /// No description provided for @checkinTitle.
  ///
  /// In es, this message translates to:
  /// **'Check-in'**
  String get checkinTitle;

  /// No description provided for @checkinNew.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo estás hoy?'**
  String get checkinNew;

  /// No description provided for @moodLabel.
  ///
  /// In es, this message translates to:
  /// **'Ánimo'**
  String get moodLabel;

  /// No description provided for @energyLabel.
  ///
  /// In es, this message translates to:
  /// **'Energía'**
  String get energyLabel;

  /// No description provided for @headspaceLabel.
  ///
  /// In es, this message translates to:
  /// **'Cómo te sientes por dentro'**
  String get headspaceLabel;

  /// No description provided for @needsLabel.
  ///
  /// In es, this message translates to:
  /// **'Qué necesitas'**
  String get needsLabel;

  /// No description provided for @noteLabel.
  ///
  /// In es, this message translates to:
  /// **'Algo más'**
  String get noteLabel;

  /// No description provided for @hsCalm.
  ///
  /// In es, this message translates to:
  /// **'Calma'**
  String get hsCalm;

  /// No description provided for @hsPlayful.
  ///
  /// In es, this message translates to:
  /// **'Juguetón/a'**
  String get hsPlayful;

  /// No description provided for @hsLow.
  ///
  /// In es, this message translates to:
  /// **'Bajón'**
  String get hsLow;

  /// No description provided for @hsDeep.
  ///
  /// In es, this message translates to:
  /// **'Muy dentro del rol'**
  String get hsDeep;

  /// No description provided for @needCuddles.
  ///
  /// In es, this message translates to:
  /// **'Mimos'**
  String get needCuddles;

  /// No description provided for @needSpace.
  ///
  /// In es, this message translates to:
  /// **'Espacio'**
  String get needSpace;

  /// No description provided for @needTalk.
  ///
  /// In es, this message translates to:
  /// **'Hablar'**
  String get needTalk;

  /// No description provided for @needFood.
  ///
  /// In es, this message translates to:
  /// **'Comer algo'**
  String get needFood;

  /// No description provided for @needRest.
  ///
  /// In es, this message translates to:
  /// **'Descansar'**
  String get needRest;

  /// No description provided for @checkinEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay check-ins.'**
  String get checkinEmpty;

  /// No description provided for @checkinSaved.
  ///
  /// In es, this message translates to:
  /// **'Check-in guardado'**
  String get checkinSaved;

  /// No description provided for @checkinHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get checkinHistory;

  /// No description provided for @lowMoodNote.
  ///
  /// In es, this message translates to:
  /// **'Si hoy no estás bien, puedes poner el semáforo en amarillo o rojo.'**
  String get lowMoodNote;

  /// No description provided for @consentTitle.
  ///
  /// In es, this message translates to:
  /// **'Consentimiento'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In es, this message translates to:
  /// **'Cada persona responde por sí misma. Un «no» siempre se respeta y se puede cambiar cuando quieras.'**
  String get consentIntro;

  /// No description provided for @consentNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get consentNo;

  /// No description provided for @consentMaybe.
  ///
  /// In es, this message translates to:
  /// **'Quizá'**
  String get consentMaybe;

  /// No description provided for @consentYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get consentYes;

  /// No description provided for @consentAddItem.
  ///
  /// In es, this message translates to:
  /// **'Añadir tema'**
  String get consentAddItem;

  /// No description provided for @consentItemField.
  ///
  /// In es, this message translates to:
  /// **'Tema o práctica'**
  String get consentItemField;

  /// No description provided for @consentEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay temas. Añade los que queráis hablar.'**
  String get consentEmpty;

  /// No description provided for @consentSuggest.
  ///
  /// In es, this message translates to:
  /// **'Añadir ideas básicas'**
  String get consentSuggest;

  /// No description provided for @consentStatusYes.
  ///
  /// In es, this message translates to:
  /// **'Ambas partes: sí'**
  String get consentStatusYes;

  /// No description provided for @consentStatusMaybe.
  ///
  /// In es, this message translates to:
  /// **'Hay un «quizá»: hablarlo'**
  String get consentStatusMaybe;

  /// No description provided for @consentStatusNo.
  ///
  /// In es, this message translates to:
  /// **'Hay un «no»: no se hace'**
  String get consentStatusNo;

  /// No description provided for @consentStatusPending.
  ///
  /// In es, this message translates to:
  /// **'Falta responder'**
  String get consentStatusPending;

  /// No description provided for @sugCollar.
  ///
  /// In es, this message translates to:
  /// **'Collar'**
  String get sugCollar;

  /// No description provided for @sugLeash.
  ///
  /// In es, this message translates to:
  /// **'Correa'**
  String get sugLeash;

  /// No description provided for @sugPetNames.
  ///
  /// In es, this message translates to:
  /// **'Apodos de mascota'**
  String get sugPetNames;

  /// No description provided for @sugCrawling.
  ///
  /// In es, this message translates to:
  /// **'Moverse a cuatro patas'**
  String get sugCrawling;

  /// No description provided for @sugHeadspace.
  ///
  /// In es, this message translates to:
  /// **'Entrar en el rol de mascota'**
  String get sugHeadspace;

  /// No description provided for @sugPhotos.
  ///
  /// In es, this message translates to:
  /// **'Fotos o vídeos (solo para vosotros)'**
  String get sugPhotos;

  /// No description provided for @sugPublic.
  ///
  /// In es, this message translates to:
  /// **'Juego en público discreto'**
  String get sugPublic;

  /// No description provided for @sugTreats.
  ///
  /// In es, this message translates to:
  /// **'Premios con comida'**
  String get sugTreats;

  /// No description provided for @rulesTitle.
  ///
  /// In es, this message translates to:
  /// **'Protocolos y contrato'**
  String get rulesTitle;

  /// No description provided for @rulesIntro.
  ///
  /// In es, this message translates to:
  /// **'Acuerdos de vuestra dinámica. Si cambia el texto, hay que volver a aceptarlo.'**
  String get rulesIntro;

  /// No description provided for @newRule.
  ///
  /// In es, this message translates to:
  /// **'Nuevo protocolo'**
  String get newRule;

  /// No description provided for @editRule.
  ///
  /// In es, this message translates to:
  /// **'Editar protocolo'**
  String get editRule;

  /// No description provided for @ruleTitleField.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get ruleTitleField;

  /// No description provided for @ruleTextField.
  ///
  /// In es, this message translates to:
  /// **'Texto del acuerdo'**
  String get ruleTextField;

  /// No description provided for @ruleVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión {n}'**
  String ruleVersion(int n);

  /// No description provided for @ruleAccept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get ruleAccept;

  /// No description provided for @ruleAccepted.
  ///
  /// In es, this message translates to:
  /// **'Aceptado'**
  String get ruleAccepted;

  /// No description provided for @ruleWaiting.
  ///
  /// In es, this message translates to:
  /// **'Falta aceptar: {names}'**
  String ruleWaiting(String names);

  /// No description provided for @ruleEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay protocolos. Quien guía puede escribir el primero.'**
  String get ruleEmpty;

  /// No description provided for @ruleHistory.
  ///
  /// In es, this message translates to:
  /// **'Versiones anteriores'**
  String get ruleHistory;

  /// No description provided for @roleDom.
  ///
  /// In es, this message translates to:
  /// **'Dom'**
  String get roleDom;

  /// No description provided for @roleSub.
  ///
  /// In es, this message translates to:
  /// **'Sub'**
  String get roleSub;

  /// No description provided for @setupAreYou.
  ///
  /// In es, this message translates to:
  /// **'¿Eres Dom o sub?'**
  String get setupAreYou;

  /// No description provided for @setupDomTitleQ.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te gusta que te llamen?'**
  String get setupDomTitleQ;

  /// No description provided for @titleMaster.
  ///
  /// In es, this message translates to:
  /// **'Master'**
  String get titleMaster;

  /// No description provided for @titleMistress.
  ///
  /// In es, this message translates to:
  /// **'Mistress'**
  String get titleMistress;

  /// No description provided for @titleDominant.
  ///
  /// In es, this message translates to:
  /// **'Dominant'**
  String get titleDominant;

  /// No description provided for @titleDominatrix.
  ///
  /// In es, this message translates to:
  /// **'Dominatrix'**
  String get titleDominatrix;

  /// No description provided for @titleDaddy.
  ///
  /// In es, this message translates to:
  /// **'Daddy'**
  String get titleDaddy;

  /// No description provided for @titleMommy.
  ///
  /// In es, this message translates to:
  /// **'Mommy'**
  String get titleMommy;

  /// No description provided for @titleCustom.
  ///
  /// In es, this message translates to:
  /// **'Otro…'**
  String get titleCustom;

  /// No description provided for @titleCustomField.
  ///
  /// In es, this message translates to:
  /// **'Tu término'**
  String get titleCustomField;

  /// No description provided for @setupSubKindQ.
  ///
  /// In es, this message translates to:
  /// **'¿Solo sub o mascota?'**
  String get setupSubKindQ;

  /// No description provided for @subOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo sub'**
  String get subOnly;

  /// No description provided for @subPet.
  ///
  /// In es, this message translates to:
  /// **'Mascota'**
  String get subPet;

  /// No description provided for @setupPetKindQ.
  ///
  /// In es, this message translates to:
  /// **'¿Qué mascota?'**
  String get setupPetKindQ;

  /// No description provided for @petPuppy.
  ///
  /// In es, this message translates to:
  /// **'Puppy'**
  String get petPuppy;

  /// No description provided for @petBunny.
  ///
  /// In es, this message translates to:
  /// **'Bunny'**
  String get petBunny;

  /// No description provided for @petKitty.
  ///
  /// In es, this message translates to:
  /// **'Kitty'**
  String get petKitty;

  /// No description provided for @setupNickname.
  ///
  /// In es, this message translates to:
  /// **'Nombre en el rol (opcional)'**
  String get setupNickname;

  /// No description provided for @setupMorePeople.
  ///
  /// In es, this message translates to:
  /// **'Tu pareja se unirá desde su propia cuenta con un código de invitación.'**
  String get setupMorePeople;

  /// No description provided for @personTitle.
  ///
  /// In es, this message translates to:
  /// **'Título (Master, Daddy, Puppy…)'**
  String get personTitle;

  /// No description provided for @errNotAgreed.
  ///
  /// In es, this message translates to:
  /// **'Esta consecuencia no está aceptada de antemano.'**
  String get errNotAgreed;

  /// No description provided for @tabIdeas.
  ///
  /// In es, this message translates to:
  /// **'Ideas'**
  String get tabIdeas;

  /// No description provided for @ideasIntro.
  ///
  /// In es, this message translates to:
  /// **'Ideas para inspiraros. Tocad una para añadirla y ajustadla a vuestro gusto.'**
  String get ideasIntro;

  /// No description provided for @addIdea.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get addIdea;

  /// No description provided for @suggestReward.
  ///
  /// In es, this message translates to:
  /// **'Sugerir premio'**
  String get suggestReward;

  /// No description provided for @rewardSuggested.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia enviada'**
  String get rewardSuggested;

  /// No description provided for @tabSuggestions.
  ///
  /// In es, this message translates to:
  /// **'Sugerencias'**
  String get tabSuggestions;

  /// No description provided for @notesTitle.
  ///
  /// In es, this message translates to:
  /// **'Comentarios'**
  String get notesTitle;

  /// No description provided for @addNote.
  ///
  /// In es, this message translates to:
  /// **'Añadir comentario'**
  String get addNote;

  /// No description provided for @noteField.
  ///
  /// In es, this message translates to:
  /// **'Comentario'**
  String get noteField;

  /// No description provided for @noNotes.
  ///
  /// In es, this message translates to:
  /// **'Sin comentarios aún.'**
  String get noNotes;

  /// No description provided for @modConsequences.
  ///
  /// In es, this message translates to:
  /// **'Consecuencias'**
  String get modConsequences;

  /// No description provided for @consIntro.
  ///
  /// In es, this message translates to:
  /// **'Correcciones pactadas de antemano. Solo se aplican si la persona las aceptó, y nunca durante una pausa.'**
  String get consIntro;

  /// No description provided for @newConsequence.
  ///
  /// In es, this message translates to:
  /// **'Nueva consecuencia'**
  String get newConsequence;

  /// No description provided for @suggestConsequence.
  ///
  /// In es, this message translates to:
  /// **'Sugerir consecuencia'**
  String get suggestConsequence;

  /// No description provided for @consTitleField.
  ///
  /// In es, this message translates to:
  /// **'En qué consiste'**
  String get consTitleField;

  /// No description provided for @consDescField.
  ///
  /// In es, this message translates to:
  /// **'Detalles'**
  String get consDescField;

  /// No description provided for @consPenaltyField.
  ///
  /// In es, this message translates to:
  /// **'Descuento de puntos (0 = ninguno)'**
  String get consPenaltyField;

  /// No description provided for @consIntensityField.
  ///
  /// In es, this message translates to:
  /// **'Intensidad'**
  String get consIntensityField;

  /// No description provided for @intensity1.
  ///
  /// In es, this message translates to:
  /// **'Suave'**
  String get intensity1;

  /// No description provided for @intensity2.
  ///
  /// In es, this message translates to:
  /// **'Media'**
  String get intensity2;

  /// No description provided for @intensity3.
  ///
  /// In es, this message translates to:
  /// **'Fuerte'**
  String get intensity3;

  /// No description provided for @consAgree.
  ///
  /// In es, this message translates to:
  /// **'Aceptar de antemano'**
  String get consAgree;

  /// No description provided for @consRevoke.
  ///
  /// In es, this message translates to:
  /// **'Retirar aceptación'**
  String get consRevoke;

  /// No description provided for @consWaiting.
  ///
  /// In es, this message translates to:
  /// **'Sin aceptar aún'**
  String get consWaiting;

  /// No description provided for @consApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get consApply;

  /// No description provided for @consApplied.
  ///
  /// In es, this message translates to:
  /// **'Consecuencia aplicada'**
  String get consApplied;

  /// No description provided for @consApplyConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Aplicar esta consecuencia?'**
  String get consApplyConfirmTitle;

  /// No description provided for @consApplyConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Confirmad que ahora ambos estáis bien y de acuerdo.'**
  String get consApplyConfirmBody;

  /// No description provided for @consEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay consecuencias. Quien guía puede crear la primera o elegir una idea.'**
  String get consEmpty;

  /// No description provided for @tabAgreed.
  ///
  /// In es, this message translates to:
  /// **'Pactadas'**
  String get tabAgreed;

  /// No description provided for @consSuggested.
  ///
  /// In es, this message translates to:
  /// **'Sugerida por {name}'**
  String consSuggested(String name);

  /// No description provided for @tipReward01.
  ///
  /// In es, this message translates to:
  /// **'Masaje o mimos de 15 minutos'**
  String get tipReward01;

  /// No description provided for @tipCons01.
  ///
  /// In es, this message translates to:
  /// **'Sin postre esta noche'**
  String get tipCons01;

  /// No description provided for @tipReward02.
  ///
  /// In es, this message translates to:
  /// **'Elegir la cena'**
  String get tipReward02;

  /// No description provided for @tipCons02.
  ///
  /// In es, this message translates to:
  /// **'Acostarse 30 minutos antes'**
  String get tipCons02;

  /// No description provided for @tipReward03.
  ///
  /// In es, this message translates to:
  /// **'Día sin tareas obligatorias'**
  String get tipReward03;

  /// No description provided for @tipCons03.
  ///
  /// In es, this message translates to:
  /// **'Una tarea extra de la casa'**
  String get tipCons03;

  /// No description provided for @tipReward04.
  ///
  /// In es, this message translates to:
  /// **'Noche de película a su elección'**
  String get tipReward04;

  /// No description provided for @tipCons04.
  ///
  /// In es, this message translates to:
  /// **'Escribir una frase de reflexión'**
  String get tipCons04;

  /// No description provided for @tipReward05.
  ///
  /// In es, this message translates to:
  /// **'Paseo especial por un lugar nuevo'**
  String get tipReward05;

  /// No description provided for @tipCons05.
  ///
  /// In es, this message translates to:
  /// **'Pausa tranquila de 5 minutos'**
  String get tipCons05;

  /// No description provided for @tipReward06.
  ///
  /// In es, this message translates to:
  /// **'Su premio favorito'**
  String get tipReward06;

  /// No description provided for @tipCons06.
  ///
  /// In es, this message translates to:
  /// **'Sin elegir la película'**
  String get tipCons06;

  /// No description provided for @tipReward07.
  ///
  /// In es, this message translates to:
  /// **'Sesión de cepillado y relax'**
  String get tipReward07;

  /// No description provided for @tipCons07.
  ///
  /// In es, this message translates to:
  /// **'Un día sin su juego favorito'**
  String get tipCons07;

  /// No description provided for @tipReward08.
  ///
  /// In es, this message translates to:
  /// **'Un detalle o juguete nuevo'**
  String get tipReward08;

  /// No description provided for @tipCons08.
  ///
  /// In es, this message translates to:
  /// **'Conversación sobre lo ocurrido'**
  String get tipCons08;

  /// No description provided for @tipReward09.
  ///
  /// In es, this message translates to:
  /// **'Desayuno en la cama'**
  String get tipReward09;

  /// No description provided for @tipCons09.
  ///
  /// In es, this message translates to:
  /// **'Sin mimos hasta la noche'**
  String get tipCons09;

  /// No description provided for @tipReward10.
  ///
  /// In es, this message translates to:
  /// **'Elegir la música del día'**
  String get tipReward10;

  /// No description provided for @tipCons10.
  ///
  /// In es, this message translates to:
  /// **'Perder un pequeño privilegio por un día'**
  String get tipCons10;

  /// No description provided for @gearTitle.
  ///
  /// In es, this message translates to:
  /// **'Accesorios'**
  String get gearTitle;

  /// No description provided for @newGear.
  ///
  /// In es, this message translates to:
  /// **'Nuevo accesorio'**
  String get newGear;

  /// No description provided for @editGear.
  ///
  /// In es, this message translates to:
  /// **'Editar accesorio'**
  String get editGear;

  /// No description provided for @gearName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get gearName;

  /// No description provided for @gearType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get gearType;

  /// No description provided for @gearNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get gearNotes;

  /// No description provided for @gearOwner.
  ///
  /// In es, this message translates to:
  /// **'De quién es'**
  String get gearOwner;

  /// No description provided for @gearNobody.
  ///
  /// In es, this message translates to:
  /// **'De nadie en concreto'**
  String get gearNobody;

  /// No description provided for @gearNeverCleaned.
  ///
  /// In es, this message translates to:
  /// **'Sin limpiar aún'**
  String get gearNeverCleaned;

  /// No description provided for @gearMarkCleaned.
  ///
  /// In es, this message translates to:
  /// **'Marcar limpio'**
  String get gearMarkCleaned;

  /// No description provided for @gearNeedsCleaning.
  ///
  /// In es, this message translates to:
  /// **'Toca limpiar'**
  String get gearNeedsCleaning;

  /// No description provided for @gearClean.
  ///
  /// In es, this message translates to:
  /// **'Limpio'**
  String get gearClean;

  /// No description provided for @gearEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay accesorios.'**
  String get gearEmpty;

  /// No description provided for @gearFavorite.
  ///
  /// In es, this message translates to:
  /// **'Favorito'**
  String get gearFavorite;

  /// No description provided for @gtCollar.
  ///
  /// In es, this message translates to:
  /// **'Collar'**
  String get gtCollar;

  /// No description provided for @gtLeash.
  ///
  /// In es, this message translates to:
  /// **'Correa'**
  String get gtLeash;

  /// No description provided for @gtEars.
  ///
  /// In es, this message translates to:
  /// **'Orejas'**
  String get gtEars;

  /// No description provided for @gtTail.
  ///
  /// In es, this message translates to:
  /// **'Cola'**
  String get gtTail;

  /// No description provided for @gtMask.
  ///
  /// In es, this message translates to:
  /// **'Máscara'**
  String get gtMask;

  /// No description provided for @gtBed.
  ///
  /// In es, this message translates to:
  /// **'Cama'**
  String get gtBed;

  /// No description provided for @gtToy.
  ///
  /// In es, this message translates to:
  /// **'Juguete'**
  String get gtToy;

  /// No description provided for @gtBowl.
  ///
  /// In es, this message translates to:
  /// **'Cuenco'**
  String get gtBowl;

  /// No description provided for @gtOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get gtOther;

  /// No description provided for @scenesTitle.
  ///
  /// In es, this message translates to:
  /// **'Escenas'**
  String get scenesTitle;

  /// No description provided for @newScene.
  ///
  /// In es, this message translates to:
  /// **'Nueva escena'**
  String get newScene;

  /// No description provided for @editScene.
  ///
  /// In es, this message translates to:
  /// **'Editar escena'**
  String get editScene;

  /// No description provided for @sceneTitleField.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get sceneTitleField;

  /// No description provided for @sceneDateField.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get sceneDateField;

  /// No description provided for @sceneParticipants.
  ///
  /// In es, this message translates to:
  /// **'Quién participa'**
  String get sceneParticipants;

  /// No description provided for @scenePlanField.
  ///
  /// In es, this message translates to:
  /// **'Plan'**
  String get scenePlanField;

  /// No description provided for @sceneAftercareField.
  ///
  /// In es, this message translates to:
  /// **'Cuidados posteriores previstos'**
  String get sceneAftercareField;

  /// No description provided for @statusPlanned.
  ///
  /// In es, this message translates to:
  /// **'Planificada'**
  String get statusPlanned;

  /// No description provided for @statusDone.
  ///
  /// In es, this message translates to:
  /// **'Hecha'**
  String get statusDone;

  /// No description provided for @statusCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get statusCancelled;

  /// No description provided for @sceneMarkDone.
  ///
  /// In es, this message translates to:
  /// **'Marcar como hecha'**
  String get sceneMarkDone;

  /// No description provided for @sceneRatingField.
  ///
  /// In es, this message translates to:
  /// **'Valoración (0 a 5)'**
  String get sceneRatingField;

  /// No description provided for @sceneLogField.
  ///
  /// In es, this message translates to:
  /// **'Cómo fue'**
  String get sceneLogField;

  /// No description provided for @sceneAftercareDone.
  ///
  /// In es, this message translates to:
  /// **'Cuidados posteriores hechos'**
  String get sceneAftercareDone;

  /// No description provided for @sceneEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay escenas.'**
  String get sceneEmpty;

  /// No description provided for @sceneUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Próximas'**
  String get sceneUpcoming;

  /// No description provided for @scenePast.
  ///
  /// In es, this message translates to:
  /// **'Pasadas'**
  String get scenePast;

  /// No description provided for @sceneCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar escena'**
  String get sceneCancel;

  /// No description provided for @sceneRatingOf.
  ///
  /// In es, this message translates to:
  /// **'Valoración {n} de 5'**
  String sceneRatingOf(int n);

  /// No description provided for @sceneCancelTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar esta escena?'**
  String get sceneCancelTitle;

  /// No description provided for @sceneCancelBody.
  ///
  /// In es, this message translates to:
  /// **'Quedará marcada como cancelada.'**
  String get sceneCancelBody;

  /// No description provided for @sceneSafetyNote.
  ///
  /// In es, this message translates to:
  /// **'Antes de empezar, repasad el consentimiento y la palabra de seguridad.'**
  String get sceneSafetyNote;

  /// No description provided for @calendarTitle.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get calendarTitle;

  /// No description provided for @calendarNoEvents.
  ///
  /// In es, this message translates to:
  /// **'Nada para este día.'**
  String get calendarNoEvents;

  /// No description provided for @calendarScenes.
  ///
  /// In es, this message translates to:
  /// **'Escenas'**
  String get calendarScenes;

  /// No description provided for @calendarTasks.
  ///
  /// In es, this message translates to:
  /// **'Tareas puntuales'**
  String get calendarTasks;

  /// No description provided for @authTitle.
  ///
  /// In es, this message translates to:
  /// **'Entra a YouAndMe'**
  String get authTitle;

  /// No description provided for @authSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Necesitas una cuenta para usar la app y compartirla con tu pareja.'**
  String get authSubtitle;

  /// No description provided for @tabSignIn.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get tabSignIn;

  /// No description provided for @tabSignUp.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get tabSignUp;

  /// No description provided for @emailField.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get emailField;

  /// No description provided for @passwordField.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordField;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @passwordHint.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres'**
  String get passwordHint;

  /// No description provided for @signInButton.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get signInButton;

  /// No description provided for @signUpButton.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get signUpButton;

  /// No description provided for @googleButton.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get googleButton;

  /// No description provided for @orDivider.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get orDivider;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @resetSent.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos un correo para cambiar la contraseña.'**
  String get resetSent;

  /// No description provided for @confirmEmailSent.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo y confirma la cuenta para entrar.'**
  String get confirmEmailSent;

  /// No description provided for @ageCheck.
  ///
  /// In es, this message translates to:
  /// **'Tengo 18 años o más'**
  String get ageCheck;

  /// No description provided for @ageRequired.
  ///
  /// In es, this message translates to:
  /// **'Debes ser mayor de 18 años.'**
  String get ageRequired;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get errInvalidCredentials;

  /// No description provided for @errEmailNotConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu correo antes de entrar.'**
  String get errEmailNotConfirmed;

  /// No description provided for @errWeakPassword.
  ///
  /// In es, this message translates to:
  /// **'La contraseña es demasiado débil.'**
  String get errWeakPassword;

  /// No description provided for @errAlreadyRegistered.
  ///
  /// In es, this message translates to:
  /// **'Ese correo ya tiene una cuenta.'**
  String get errAlreadyRegistered;

  /// No description provided for @errNetwork.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión con el servidor. Inténtalo de nuevo.'**
  String get errNetwork;

  /// No description provided for @errUnknown.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Inténtalo de nuevo.'**
  String get errUnknown;

  /// No description provided for @signOut.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOut;

  /// No description provided for @accountTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get accountTitle;

  /// No description provided for @signedInAs.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada como {email}'**
  String signedInAs(String email);

  /// No description provided for @emailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo válido.'**
  String get emailInvalid;

  /// No description provided for @passwordShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña necesita al menos 8 caracteres.'**
  String get passwordShort;

  /// No description provided for @setupModeCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear nuestra dinámica'**
  String get setupModeCreate;

  /// No description provided for @setupModeJoin.
  ///
  /// In es, this message translates to:
  /// **'Unirme con un código'**
  String get setupModeJoin;

  /// No description provided for @joinCodeField.
  ///
  /// In es, this message translates to:
  /// **'Código de invitación'**
  String get joinCodeField;

  /// No description provided for @joinCodeHelp.
  ///
  /// In es, this message translates to:
  /// **'Te lo da tu pareja desde Ajustes → Invitar a tu pareja.'**
  String get joinCodeHelp;

  /// No description provided for @joinCodeMissing.
  ///
  /// In es, this message translates to:
  /// **'Escribe el código de invitación.'**
  String get joinCodeMissing;

  /// No description provided for @errInviteInvalid.
  ///
  /// In es, this message translates to:
  /// **'El código no es válido o ha caducado. Pide uno nuevo a tu pareja.'**
  String get errInviteInvalid;

  /// No description provided for @dynamicSection.
  ///
  /// In es, this message translates to:
  /// **'Dinámica'**
  String get dynamicSection;

  /// No description provided for @dynamicLinked.
  ///
  /// In es, this message translates to:
  /// **'Vinculada a tu cuenta'**
  String get dynamicLinked;

  /// No description provided for @inviteTitle.
  ///
  /// In es, this message translates to:
  /// **'Invitar a tu pareja'**
  String get inviteTitle;

  /// No description provided for @inviteSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea un código de un solo uso, válido 48 horas.'**
  String get inviteSubtitle;

  /// No description provided for @inviteRoleQ.
  ///
  /// In es, this message translates to:
  /// **'¿Qué será tu pareja?'**
  String get inviteRoleQ;

  /// No description provided for @inviteCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear código'**
  String get inviteCreate;

  /// No description provided for @inviteCodeTitle.
  ///
  /// In es, this message translates to:
  /// **'Código de invitación'**
  String get inviteCodeTitle;

  /// No description provided for @inviteCodeBody.
  ///
  /// In es, this message translates to:
  /// **'Dáselo a tu pareja. Debe crear su cuenta, elegir «Unirme con un código» y escribirlo. Caduca en 48 horas y solo sirve una vez.'**
  String get inviteCodeBody;

  /// No description provided for @copyCode.
  ///
  /// In es, this message translates to:
  /// **'Copiar código'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In es, this message translates to:
  /// **'Código copiado'**
  String get codeCopied;

  /// No description provided for @linkTitle.
  ///
  /// In es, this message translates to:
  /// **'Vincular a tu cuenta'**
  String get linkTitle;

  /// No description provided for @linkSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Guarda esta dinámica en tu cuenta para poder invitar a tu pareja.'**
  String get linkSubtitle;

  /// No description provided for @syncTitle.
  ///
  /// In es, this message translates to:
  /// **'Sincronización'**
  String get syncTitle;

  /// No description provided for @syncIdle.
  ///
  /// In es, this message translates to:
  /// **'Sincronizado'**
  String get syncIdle;

  /// No description provided for @syncSyncing.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando…'**
  String get syncSyncing;

  /// No description provided for @syncOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: se enviará al volver'**
  String get syncOffline;

  /// No description provided for @syncError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo sincronizar'**
  String get syncError;

  /// No description provided for @syncDisabled.
  ///
  /// In es, this message translates to:
  /// **'Vincula la dinámica para sincronizar'**
  String get syncDisabled;

  /// No description provided for @syncNow.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar ahora'**
  String get syncNow;

  /// No description provided for @syncLast.
  ///
  /// In es, this message translates to:
  /// **'Última vez: {time}'**
  String syncLast(String time);

  /// No description provided for @syncRejected.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Un cambio no se aceptó por permisos} other{{count} cambios no se aceptaron por permisos}}'**
  String syncRejected(int count);

  /// No description provided for @fontTitle.
  ///
  /// In es, this message translates to:
  /// **'Tipografía'**
  String get fontTitle;

  /// No description provided for @fontDefault.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get fontDefault;

  /// No description provided for @fontPixel.
  ///
  /// In es, this message translates to:
  /// **'Pixel (retro)'**
  String get fontPixel;

  /// No description provided for @textSizeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tamaño del texto'**
  String get textSizeTitle;

  /// No description provided for @textSizeNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In es, this message translates to:
  /// **'Grande'**
  String get textSizeLarge;

  /// No description provided for @textSizeXLarge.
  ///
  /// In es, this message translates to:
  /// **'Muy grande'**
  String get textSizeXLarge;

  /// No description provided for @fontPixelNote.
  ///
  /// In es, this message translates to:
  /// **'La letra pixel no trae tildes ni ñ: esas letras se ven con la tipografía normal.'**
  String get fontPixelNote;

  /// No description provided for @restoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes la dinámica «{name}»'**
  String restoreTitle(String name);

  /// No description provided for @restoreBody.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta ya pertenece a una dinámica. Recupérala para traer aquí todos vuestros datos.'**
  String get restoreBody;

  /// No description provided for @restoreAction.
  ///
  /// In es, this message translates to:
  /// **'Recuperar mi dinámica'**
  String get restoreAction;

  /// No description provided for @syncLive.
  ///
  /// In es, this message translates to:
  /// **'En vivo'**
  String get syncLive;

  /// No description provided for @dangerZone.
  ///
  /// In es, this message translates to:
  /// **'Zona de peligro'**
  String get dangerZone;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'Borrar mi cuenta'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountHint.
  ///
  /// In es, this message translates to:
  /// **'Elimina tu cuenta y los datos de este dispositivo. No se puede deshacer.'**
  String get deleteAccountHint;

  /// No description provided for @deleteAccountBody.
  ///
  /// In es, this message translates to:
  /// **'Se borrará tu cuenta para siempre y tus notas privadas del diario. Si tu pareja sigue en la dinámica, ella conserva lo compartido y la dinámica continúa; si estabas solo, la dinámica se elimina entera. Antes puedes copiar tus datos en «Copiar copia de seguridad».'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountAction.
  ///
  /// In es, this message translates to:
  /// **'Borrar para siempre'**
  String get deleteAccountAction;

  /// No description provided for @deleteAccountType.
  ///
  /// In es, this message translates to:
  /// **'Para confirmar, escribe tu correo: {email}'**
  String deleteAccountType(String email);

  /// No description provided for @taskDeadline.
  ///
  /// In es, this message translates to:
  /// **'Hora límite'**
  String get taskDeadline;

  /// No description provided for @taskDeadlineHint.
  ///
  /// In es, this message translates to:
  /// **'Sin hora límite'**
  String get taskDeadlineHint;

  /// No description provided for @dueToday.
  ///
  /// In es, this message translates to:
  /// **'Para hoy'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In es, this message translates to:
  /// **'Para mañana'**
  String get dueTomorrow;

  /// No description provided for @dueOnDate.
  ///
  /// In es, this message translates to:
  /// **'Para el {date}'**
  String dueOnDate(String date);

  /// No description provided for @dueWasDate.
  ///
  /// In es, this message translates to:
  /// **'Venció el {date}'**
  String dueWasDate(String date);

  /// No description provided for @taskRequiresPhoto.
  ///
  /// In es, this message translates to:
  /// **'Pedir foto como prueba'**
  String get taskRequiresPhoto;

  /// No description provided for @taskRequiresPhotoHint.
  ///
  /// In es, this message translates to:
  /// **'Se envía cifrada, se borra en 24 horas y tú la apruebas.'**
  String get taskRequiresPhotoHint;

  /// No description provided for @tagPhoto.
  ///
  /// In es, this message translates to:
  /// **'Pide foto'**
  String get tagPhoto;

  /// No description provided for @proofTake.
  ///
  /// In es, this message translates to:
  /// **'Hacer la foto de prueba'**
  String get proofTake;

  /// No description provided for @proofSendTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Enviar esta foto?'**
  String get proofSendTitle;

  /// No description provided for @proofPrivacyNote.
  ///
  /// In es, this message translates to:
  /// **'Va cifrada: solo la pueden abrir vuestros dispositivos. Se borra en 24 horas y la app no la guarda en la galería. Aun así, quien la ve podría hacer una captura.'**
  String get proofPrivacyNote;

  /// No description provided for @proofSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get proofSend;

  /// No description provided for @proofSending.
  ///
  /// In es, this message translates to:
  /// **'Cifrando y enviando…'**
  String get proofSending;

  /// No description provided for @proofSent.
  ///
  /// In es, this message translates to:
  /// **'Foto enviada, pendiente de revisión'**
  String get proofSent;

  /// No description provided for @proofSendError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar. Revisa tu conexión.'**
  String get proofSendError;

  /// No description provided for @proofCameraError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la cámara'**
  String get proofCameraError;

  /// No description provided for @proofNoRecipient.
  ///
  /// In es, this message translates to:
  /// **'Tu pareja tiene que abrir primero la app actualizada (con conexión) para poder recibir fotos.'**
  String get proofNoRecipient;

  /// No description provided for @proofView.
  ///
  /// In es, this message translates to:
  /// **'Ver foto'**
  String get proofView;

  /// No description provided for @proofDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar foto'**
  String get proofDelete;

  /// No description provided for @proofClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get proofClose;

  /// No description provided for @proofGone.
  ///
  /// In es, this message translates to:
  /// **'Foto borrada o caducada'**
  String get proofGone;

  /// No description provided for @proofNotForDevice.
  ///
  /// In es, this message translates to:
  /// **'Este móvil no puede abrir esta foto. Suele pasar si se envió antes de instalar o reinstalar la app aquí. Pide que la envíen otra vez.'**
  String get proofNotForDevice;

  /// No description provided for @proofLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la foto'**
  String get proofLoadError;

  /// No description provided for @pushTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos en este móvil'**
  String get pushTitle;

  /// No description provided for @pushSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Mensajes, tareas nuevas y cosas por revisar. El aviso nunca muestra el contenido.'**
  String get pushSubtitle;

  /// No description provided for @pushFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron activar. Revisa el permiso de notificaciones y la conexión.'**
  String get pushFailed;

  /// No description provided for @rewardEmoji.
  ///
  /// In es, this message translates to:
  /// **'Emoji'**
  String get rewardEmoji;

  /// No description provided for @rewardEmojiOther.
  ///
  /// In es, this message translates to:
  /// **'O escribe cualquier otro'**
  String get rewardEmojiOther;

  /// No description provided for @editReward.
  ///
  /// In es, this message translates to:
  /// **'Editar premio'**
  String get editReward;

  /// No description provided for @editConsequence.
  ///
  /// In es, this message translates to:
  /// **'Editar consecuencia'**
  String get editConsequence;

  /// No description provided for @consAgreeAgain.
  ///
  /// In es, this message translates to:
  /// **'Como cambió, tiene que volver a aceptarse.'**
  String get consAgreeAgain;

  /// No description provided for @taskUntil.
  ///
  /// In es, this message translates to:
  /// **'Hasta las {time}'**
  String taskUntil(String time);

  /// No description provided for @taskOverdue.
  ///
  /// In es, this message translates to:
  /// **'Venció a las {time}'**
  String taskOverdue(String time);

  /// No description provided for @clear.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get clear;

  /// No description provided for @chatTitle.
  ///
  /// In es, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe un mensaje'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get chatSend;

  /// No description provided for @chatEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay mensajes. Escribid aquí cuando no estéis juntos.'**
  String get chatEmpty;

  /// No description provided for @chatToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get chatYesterday;

  /// No description provided for @chatDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar este mensaje?'**
  String get chatDeleteTitle;

  /// No description provided for @chatDeleteBody.
  ///
  /// In es, this message translates to:
  /// **'Se borra para todas las personas del grupo.'**
  String get chatDeleteBody;

  /// No description provided for @reminderChannel.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios de tareas'**
  String get reminderChannel;

  /// No description provided for @reminderBeforeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tarea por vencer'**
  String get reminderBeforeTitle;

  /// No description provided for @reminderBeforeGeneric.
  ///
  /// In es, this message translates to:
  /// **'Una tarea vence en {when}.'**
  String reminderBeforeGeneric(String when);

  /// No description provided for @reminderBeforeNamed.
  ///
  /// In es, this message translates to:
  /// **'«{task}» vence a las {time}.'**
  String reminderBeforeNamed(String task, String time);

  /// No description provided for @reminderDailyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus tareas de hoy'**
  String get reminderDailyTitle;

  /// No description provided for @reminderDaily.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, one{Hoy tienes 1 tarea pendiente.} other{Hoy tienes {n} tareas pendientes.}}'**
  String reminderDaily(int n);

  /// No description provided for @reminderMinutes.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, one{1 minuto} other{{n} minutos}}'**
  String reminderMinutes(int n);

  /// No description provided for @reminderHours.
  ///
  /// In es, this message translates to:
  /// **'{n, plural, one{1 hora} other{{n} horas}}'**
  String reminderHours(int n);

  /// No description provided for @remindersTitle.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios de tareas'**
  String get remindersTitle;

  /// No description provided for @remindersSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos en este móvil para que no se te pasen. Cada persona elige los suyos.'**
  String get remindersSubtitle;

  /// No description provided for @remindersDenied.
  ///
  /// In es, this message translates to:
  /// **'Activa los avisos de YouAndMe en los ajustes del móvil.'**
  String get remindersDenied;

  /// No description provided for @remindersBefore.
  ///
  /// In es, this message translates to:
  /// **'Antes de la hora límite'**
  String get remindersBefore;

  /// No description provided for @remindersBeforeHow.
  ///
  /// In es, this message translates to:
  /// **'Avisar con esta antelación:'**
  String get remindersBeforeHow;

  /// No description provided for @remindersDaily.
  ///
  /// In es, this message translates to:
  /// **'Resumen del día'**
  String get remindersDaily;

  /// No description provided for @remindersDailyAt.
  ///
  /// In es, this message translates to:
  /// **'A las {time}'**
  String remindersDailyAt(String time);

  /// No description provided for @remindersNames.
  ///
  /// In es, this message translates to:
  /// **'Los nombres de las tareas solo salen si activas «Mostrar nombres y notas» en Widgets.'**
  String get remindersNames;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
