// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'YouAndMe';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get undo => 'Deshacer';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get back => 'Volver';

  @override
  String get add => 'Añadir';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Cerrar';

  @override
  String get yes => 'Sí';

  @override
  String get none => 'Ninguno';

  @override
  String missingField(String field) {
    return 'Falta: $field';
  }

  @override
  String get copied => 'Copiado al portapapeles';

  @override
  String get navHome => 'Inicio';

  @override
  String get navTasks => 'Tareas';

  @override
  String get navTrain => 'Entrenar';

  @override
  String get navMore => 'Más';

  @override
  String get navSectionMain => 'Principal';

  @override
  String get navSectionModules => 'Módulos';

  @override
  String get navSectionAccount => 'Cuenta';

  @override
  String get pointsName => 'Good puppy points';

  @override
  String get pointsAbbr => 'GPP';

  @override
  String ptsPlus(int n, String unit) {
    return '+$n $unit';
  }

  @override
  String ptsMinus(int n, String unit) {
    return '−$n $unit';
  }

  @override
  String ptsAmount(int n, String unit) {
    return '$n $unit';
  }

  @override
  String semPoints(String n, String name) {
    return '$n $name';
  }

  @override
  String get roleHandler => 'Handler';

  @override
  String get rolePet => 'Pup';

  @override
  String get roleSwitch => 'Switch';

  @override
  String get roleOther => 'Otro';

  @override
  String get errPausedRed =>
      'La dinámica está en pausa roja. Primero, cuidaros.';

  @override
  String get errPausedYellow =>
      'La dinámica está en pausa amarilla. Hablad antes de continuar.';

  @override
  String get errInsufficient => 'No alcanzan los puntos.';

  @override
  String get errNotAllowed => 'Esta acción corresponde a quien guía.';

  @override
  String get trafficLight => 'Semáforo';

  @override
  String get lightGreen => 'Verde · todo bien';

  @override
  String get lightYellow => 'Amarillo · bajemos el ritmo';

  @override
  String get lightRed => 'Rojo · paramos todo';

  @override
  String get lightYellowDesc => 'Se detienen correcciones y descuentos.';

  @override
  String get lightRedDesc =>
      'Se pausan tareas, canjes y entrenamiento. Primero, el cuidado.';

  @override
  String pauseBannerYellow(String name) {
    return 'Pausa amarilla de $name';
  }

  @override
  String pauseBannerRed(String name) {
    return 'Pausa roja de $name';
  }

  @override
  String get resume => 'Reanudar';

  @override
  String get resumeConfirmTitle => '¿Reanudar?';

  @override
  String get resumeConfirmBody =>
      'Reanudad solo si ambos estáis bien y lo habéis hablado.';

  @override
  String get safetyNote =>
      'La palabra de seguridad en la app no sustituye la que acordáis para cuando no hay teléfono a mano.';

  @override
  String get safewordRed => 'Palabra roja';

  @override
  String get safewordYellow => 'Palabra amarilla';

  @override
  String get safewordRedDefault => 'Rojo';

  @override
  String get safewordYellowDefault => 'Amarillo';

  @override
  String get setupTitle => 'Bienvenide a YouAndMe';

  @override
  String get setupSubtitle =>
      'Un espacio privado para vuestra dinámica. Primero cuéntanos sobre ti.';

  @override
  String get setupDynamicName => 'Nombre de vuestra dinámica';

  @override
  String get setupDynamicHelp =>
      'Un nombre para vuestro espacio compartido, por ejemplo \"Nuestra manada\".';

  @override
  String get setupDynamicDefault => 'Nuestra dinámica';

  @override
  String get setupYou => 'Tú';

  @override
  String get setupPartner => 'Tu pareja';

  @override
  String get setupName => 'Nombre';

  @override
  String get setupRole => 'Rol';

  @override
  String get setupStart => 'Empezar';

  @override
  String get setupLanguage => 'Idioma';

  @override
  String get setupPrivacy =>
      'Puedes poner un PIN en Ajustes. Solo para mayores de 18 años.';

  @override
  String get rewardFavTreat => 'Premio favorito';

  @override
  String get rewardCuddle => 'Mimos y rascado (10 min)';

  @override
  String get rewardMovie => 'Elegir la película';

  @override
  String get rewardPlayTime => 'Hora extra de juego';

  @override
  String get rewardDinner => 'Elegir la cena';

  @override
  String homeGreeting(String name) {
    return 'Hola, $name';
  }

  @override
  String get homeDynamicFallback => 'Nuestra dinámica';

  @override
  String get homeRituals => 'Obligatorias de hoy';

  @override
  String homeStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Racha de $n días',
      one: 'Racha de 1 día',
    );
    return '$_temp0';
  }

  @override
  String homeLevel(int n) {
    return 'Nivel $n';
  }

  @override
  String homeXp(int xp, int total) {
    return '$xp / $total XP para el siguiente nivel';
  }

  @override
  String get homeForToday => 'Para hoy';

  @override
  String get homeSeeAll => 'Ver todo';

  @override
  String get homeNothingToday => 'No hay tareas para hoy.';

  @override
  String homePendingReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n por revisar',
      one: '1 por revisar',
    );
    return '$_temp0';
  }

  @override
  String homeProposals(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n propuestas',
      one: '1 propuesta',
    );
    return '$_temp0';
  }

  @override
  String get homeNoPets => 'Aún no hay nadie con rol de mascota.';

  @override
  String homeBalanceOf(String name) {
    return 'Saldo de $name';
  }

  @override
  String get tasksTitle => 'Tareas';

  @override
  String get tabToday => 'Hoy';

  @override
  String get tabAll => 'Todas';

  @override
  String get tabReview => 'Revisar';

  @override
  String get sectionMandatory => 'Obligatorias';

  @override
  String get sectionExtra => 'Extras (opcionales)';

  @override
  String tagMandatoryPenalty(int n) {
    return 'Obligatoria · −$n si no se cumple';
  }

  @override
  String get tagMandatory => 'Obligatoria';

  @override
  String get tagExtraBonus => 'Extra · bonus';

  @override
  String get tagProposed => 'Propuesta';

  @override
  String get markDone => 'Marcar como hecha';

  @override
  String get taskDoneToast => '¡Hecha!';

  @override
  String get taskPendingApproval => 'Enviada: espera la revisión';

  @override
  String get taskMissed => 'No cumplida';

  @override
  String get newTask => 'Nueva tarea';

  @override
  String get proposeTask => 'Proponer tarea';

  @override
  String get editTask => 'Editar tarea';

  @override
  String get taskTitleField => 'Título';

  @override
  String get taskDescriptionField => 'Descripción';

  @override
  String get taskCategory => 'Categoría';

  @override
  String get taskAssignee => 'Asignada a';

  @override
  String get taskKind => 'Tipo de tarea';

  @override
  String get kindMandatory => 'Obligatoria';

  @override
  String get kindExtra => 'Extra (opcional)';

  @override
  String get taskRepeat => 'Repetición';

  @override
  String get taskImage => 'Imagen';

  @override
  String get imageFromGallery => 'Galería';

  @override
  String get imageFromCamera => 'Cámara';

  @override
  String get imageRemove => 'Quitar imagen';

  @override
  String get imageLoadError =>
      'No se pudo cargar la imagen. Toca para reintentar.';

  @override
  String imageViewLabel(String title) {
    return 'Imagen de $title';
  }

  @override
  String get imageUploading => 'Subiendo imagen…';

  @override
  String get imageErrorTooBig =>
      'La imagen pesa más de 3 MB. Elige una más pequeña.';

  @override
  String get imageErrorOffline =>
      'No se pudo subir la imagen. Revisa la conexión y vuelve a editar la tarea; lo demás se guardó.';

  @override
  String get imageErrorDenied =>
      'No tienes permiso para subir imágenes en esta dinámica.';

  @override
  String get imagePickError => 'No se pudo abrir esa imagen. Prueba con otra.';

  @override
  String get repOnce => 'Una vez';

  @override
  String get repDaily => 'Cada día';

  @override
  String get repWeekly => 'Semanal';

  @override
  String get repMonthly => 'Mensual';

  @override
  String get taskMonthDay => 'Día del mes';

  @override
  String get taskDueDay => 'Fecha';

  @override
  String get taskWeekdays => 'Días';

  @override
  String get taskPointsField => 'Puntos al cumplirla (bonus si es extra)';

  @override
  String get taskPenaltyField => 'Si no se cumple (solo obligatorias)';

  @override
  String get taskRequiresApproval => 'Requiere aprobación';

  @override
  String get taskRequiresApprovalHint =>
      'Quien guía revisa antes de dar los puntos';

  @override
  String get taskPenaltyNote =>
      'Se avisa antes de aceptar la tarea. No se aplica con el semáforo en amarillo o rojo.';

  @override
  String get taskProposeNote =>
      'Tu propuesta llega a quien guía, que fija los puntos y el descuento.';

  @override
  String get taskSaved => 'Tarea guardada';

  @override
  String get taskProposedToast => 'Propuesta enviada';

  @override
  String get accept => 'Aceptar';

  @override
  String get reject => 'Rechazar';

  @override
  String get approve => 'Aprobar';

  @override
  String get requestRedo => 'Pedir repetir';

  @override
  String get forgive => 'Perdonar';

  @override
  String proposalFrom(String name) {
    return 'Propuesta de $name';
  }

  @override
  String reviewFrom(String name) {
    return '$name envió esta tarea';
  }

  @override
  String get tabProposals => 'Propuestas';

  @override
  String get tasksEmptyHint =>
      'Aún no hay tareas. Quien guía puede crear la primera.';

  @override
  String get tasksEmptyPet => 'Aún no hay tareas. Puedes proponer una.';

  @override
  String get recentMissed => 'Descuentos recientes';

  @override
  String get catRoutine => 'Rutina';

  @override
  String get catTraining => 'Entrenamiento';

  @override
  String get catObedience => 'Obediencia';

  @override
  String get catCare => 'Cuidado';

  @override
  String get catPlay => 'Juego';

  @override
  String get catSocial => 'Socialización';

  @override
  String get catWellbeing => 'Bienestar';

  @override
  String get catCommunication => 'Comunicación';

  @override
  String get catOther => 'Otros';

  @override
  String get wd1 => 'L';

  @override
  String get wd2 => 'M';

  @override
  String get wd3 => 'X';

  @override
  String get wd4 => 'J';

  @override
  String get wd5 => 'V';

  @override
  String get wd6 => 'S';

  @override
  String get wd7 => 'D';

  @override
  String get trainTitle => 'Entrenamiento';

  @override
  String get newCommand => 'Nuevo comando';

  @override
  String get cmdName => 'Nombre';

  @override
  String get cmdCue => 'Señal o palabra';

  @override
  String get cmdPoints => 'Puntos por cada logro';

  @override
  String get cmdCategory => 'Categoría';

  @override
  String get resultFail => 'Falló';

  @override
  String get resultPartial => 'A medias';

  @override
  String get resultSuccess => '¡Logrado!';

  @override
  String get mastery0 => 'Nuevo';

  @override
  String get mastery1 => 'Aprendiz';

  @override
  String get mastery2 => 'En progreso';

  @override
  String get mastery3 => 'Competente';

  @override
  String get mastery4 => 'Experto';

  @override
  String get trainLogged => 'Intento registrado';

  @override
  String get trainEmpty =>
      'Aún no hay comandos. Quien guía puede añadir el primero.';

  @override
  String get trainNoPets => 'Primero añade a alguien con rol de mascota.';

  @override
  String get cmdCatBasic => 'Básico';

  @override
  String get cmdCatObedience => 'Obediencia';

  @override
  String get cmdCatTricks => 'Trucos';

  @override
  String get cmdCatProtocol => 'Protocolo';

  @override
  String get cmdCatPlay => 'Juego';

  @override
  String get cmdCatHome => 'Casa';

  @override
  String lastAttempts(int n) {
    return 'Últimos intentos: $n';
  }

  @override
  String get rewardsTitle => 'Premios';

  @override
  String get tabRewards => 'Premios';

  @override
  String get tabLedger => 'Libro';

  @override
  String get redeem => 'Canjear';

  @override
  String redeemedToast(String title) {
    return 'Canjeado: $title';
  }

  @override
  String missingPoints(int n) {
    return 'Faltan $n';
  }

  @override
  String get newReward => 'Nuevo premio';

  @override
  String get rewardTitleField => 'Premio';

  @override
  String get rewardCostField => 'Coste';

  @override
  String get ledgerEmpty => 'Todavía no hay movimientos.';

  @override
  String get rewardsEmpty => 'No hay premios. Quien guía puede crearlos.';

  @override
  String get kindTask => 'Tarea';

  @override
  String get kindExtraLedger => 'Extra';

  @override
  String get kindTraining => 'Entrenamiento';

  @override
  String get kindPenalty => 'Descuento';

  @override
  String get kindRedeem => 'Canje';

  @override
  String get kindManual => 'Ajuste';

  @override
  String get adjustPoints => 'Ajustar puntos';

  @override
  String get adjustAction => 'Acción';

  @override
  String get adjustAdd => 'Subir puntos';

  @override
  String get adjustRemove => 'Bajar puntos';

  @override
  String get adjustAmount => 'Cantidad';

  @override
  String get adjustReason => 'Motivo (opcional)';

  @override
  String get summaryTitle => 'Resumen';

  @override
  String get periodWeek => 'Semana';

  @override
  String get periodMonth => 'Mes';

  @override
  String get periodAll => 'Todo';

  @override
  String get kpiBalance => 'Saldo';

  @override
  String get kpiEarned => 'Ganados';

  @override
  String get kpiPenalized => 'Descontados';

  @override
  String get kpiExtras => 'Extras';

  @override
  String kpiExtrasValue(int done, int offered) {
    return '$done de $offered';
  }

  @override
  String get chartBalance => 'Saldo en el tiempo';

  @override
  String get chartCompliance => 'Cumplimiento de obligatorias';

  @override
  String get chartCategories => 'Dónde se ganan los puntos';

  @override
  String get chartMoodCalendar => 'Calendario de ánimo';

  @override
  String get moodNoCheckin => 'Sin check-in';

  @override
  String moodDayLabel(String day, String mood) {
    return '$day: $mood';
  }

  @override
  String get chartObligExtras => 'Obligatorias y extras';

  @override
  String get chartTopCommands => 'Comandos';

  @override
  String semBalanceChart(String name, int from, int to) {
    return 'Gráfico de líneas: saldo de $name, de $from a $to puntos';
  }

  @override
  String get semBarsChart =>
      'Barras: porcentaje de obligatorias cumplidas por día';

  @override
  String get semDonutChart => 'Anillo: reparto de puntos por categoría';

  @override
  String get summaryNoData => 'Todavía no hay datos suficientes.';

  @override
  String doneOfTotal(int done, int total) {
    return '$done de $total';
  }

  @override
  String summaryWho(String name) {
    return 'Resumen de $name';
  }

  @override
  String get settingsTitle => 'Ajustes y seguridad';

  @override
  String get language => 'Idioma';

  @override
  String get langSystem => 'Del dispositivo';

  @override
  String get langEs => 'Español';

  @override
  String get langEn => 'English';

  @override
  String get appearance => 'Apariencia';

  @override
  String get paletteTitle => 'Paleta (cambia botones, estrellas y gráficas)';

  @override
  String get palette_lavender => 'Lavanda';

  @override
  String get palette_rose => 'Rosa';

  @override
  String get palette_mint => 'Menta';

  @override
  String get palette_peach => 'Durazno';

  @override
  String get palette_sky => 'Cielo';

  @override
  String get palette_butter => 'Mantequilla';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get security => 'Privacidad';

  @override
  String get biometricTitle => 'Pedir huella o rostro al abrir';

  @override
  String get biometricHint => 'También al volver a la app.';

  @override
  String get biometricReason => 'Desbloquea YouAndMe';

  @override
  String get biometricButton => 'Usar huella o rostro';

  @override
  String get biometricNotSet =>
      'Primero registra una huella o rostro en los ajustes del móvil.';

  @override
  String get lockTitle => 'YouAndMe está bloqueada';

  @override
  String get keysTitle => 'Verificar claves';

  @override
  String get keysTileHint =>
      'Comprueba que las fotos van al móvil de tu pareja.';

  @override
  String get keysHint =>
      'Con los dos móviles juntos, compara: el código de «Este móvil» en uno debe ser igual al que el otro muestra para él.';

  @override
  String get keysThisPhone => 'Este móvil';

  @override
  String get keysMyOther => 'Otro dispositivo tuyo';

  @override
  String keysOf(String name) {
    return 'Dispositivo de $name';
  }

  @override
  String get keysNone =>
      'Todavía no hay otros dispositivos. Tu pareja tiene que abrir la app vinculada.';

  @override
  String get keysVerified => 'Verificado';

  @override
  String get keysUnverified => 'Sin verificar';

  @override
  String get keysMatch => 'El código coincide';

  @override
  String get keysUnverify => 'Quitar verificación';

  @override
  String get keysRemoveDevice => 'Ya no lo uso';

  @override
  String get keysWarning =>
      'Ojo: la foto también irá a un dispositivo sin verificar. Revísalo en Ajustes → Verificar claves.';

  @override
  String get checkinMine => 'Míos';

  @override
  String get checkinSharedNote => 'Quien te guía puede ver tus check-ins.';

  @override
  String checkinSubEmpty(String name) {
    return '$name todavía no ha hecho ningún check-in.';
  }

  @override
  String homeSubMood(String name) {
    return 'Cómo está $name';
  }

  @override
  String get homeSeeCheckins => 'Ver check-ins';

  @override
  String get homeSeeStats => 'Ver estadísticas';

  @override
  String get widgetTasks => 'Tareas';

  @override
  String get widgetNext => 'Siguiente';

  @override
  String get widgetCheckin => '¿Cómo estás?';

  @override
  String get widgetPoints => 'Puntos';

  @override
  String get widgetReward => 'Premio';

  @override
  String get widgetSubMood => 'Tu sub';

  @override
  String get widgetReview => 'Por revisar';

  @override
  String get widgetProgress => 'Progreso';

  @override
  String get widgetCountdown => 'Cuenta atrás';

  @override
  String get widgetOpen => 'Abre YouAndMe';

  @override
  String get widgetStale => 'Abre la app para ver el día de hoy';

  @override
  String widgetPending(int n) {
    return 'Pendientes: $n';
  }

  @override
  String get widgetAllDone => 'Todo al día';

  @override
  String get widgetNoTasks => 'Sin tareas';

  @override
  String widgetUntil(String time) {
    return 'Hasta las $time';
  }

  @override
  String get widgetNoDeadline => 'Sin hora límite';

  @override
  String get widgetLate => 'Plazo vencido';

  @override
  String get widgetNoRewards => 'Sin premios todavía';

  @override
  String get widgetRewardReady => 'Ya se puede canjear';

  @override
  String get widgetHandlerOnly => 'Solo para quien guía';

  @override
  String get widgetNoCheckin => 'Sin check-ins todavía';

  @override
  String get widgetNoEvents => 'Nada en el calendario';

  @override
  String get widgetToday => 'Hoy';

  @override
  String get widgetTomorrow => 'Mañana';

  @override
  String get widgetInDays => 'En %d días';

  @override
  String get widgetDetailsTitle => 'Mostrar nombres y notas';

  @override
  String get widgetDetailsHint => 'Se ven sin desbloquear la app.';

  @override
  String get widgetSampleTask1 => 'Preparar el desayuno';

  @override
  String get widgetSampleTask2 => 'Leer 20 minutos';

  @override
  String get widgetSampleTask3 => 'Beber agua';

  @override
  String get widgetSampleReward => 'Noche de película';

  @override
  String get widgetSampleScene => 'Cena especial';

  @override
  String get widgetTask => 'Tarea';

  @override
  String widgetMore(int n) {
    return '+$n más';
  }

  @override
  String widgetToLevel(int n, int level) {
    return 'Faltan $n para el nivel $level';
  }

  @override
  String widgetEarnedToday(int n) {
    return '+$n hoy';
  }

  @override
  String get widgetMood1 => 'Muy mal';

  @override
  String get widgetMood2 => 'Mal';

  @override
  String get widgetMood3 => 'Regular';

  @override
  String get widgetMood4 => 'Bien';

  @override
  String get widgetMood5 => 'Muy bien';

  @override
  String get widgetMonths => 'ENE,FEB,MAR,ABR,MAY,JUN,JUL,AGO,SEP,OCT,NOV,DIC';

  @override
  String get widgetsTitle => 'Widgets';

  @override
  String widgetAdd(String name) {
    return 'Añadir $name';
  }

  @override
  String get widgetAddByHand =>
      'También puedes mantener pulsada la pantalla de inicio → Widgets → YouAndMe.';

  @override
  String get pinTitle => 'Bloqueo con PIN';

  @override
  String get pinOn => 'Activado';

  @override
  String get pinOff => 'Desactivado';

  @override
  String get pinSetTitle => 'Elige un PIN de 4 a 6 números';

  @override
  String get pinEnter => 'Introduce tu PIN';

  @override
  String get pinWrong => 'PIN incorrecto';

  @override
  String get pinRemove => 'Quitar PIN';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get vocabulary => 'Vocabulario propio';

  @override
  String get vocabularyHint => 'Cambia los nombres por los que uséis.';

  @override
  String get dynamicNameLabel => 'Nombre de la dinámica';

  @override
  String get handlerLabel => 'Nombre del rol que guía';

  @override
  String get petLabel => 'Nombre del rol de mascota';

  @override
  String get pointsLabel => 'Nombre de la moneda';

  @override
  String get data => 'Datos';

  @override
  String get exportData => 'Copiar copia de seguridad';

  @override
  String get exportHint => 'Se copia sin tu PIN. Guárdala en un lugar privado.';

  @override
  String get activeProfile => 'Perfil activo';

  @override
  String showingPet(String name) {
    return 'Mostrando a $name';
  }

  @override
  String get moreTitle => 'Más';

  @override
  String get moreSubtitle => 'Todo lo de vuestra dinámica';

  @override
  String get modSummary => 'Resumen y gráficas';

  @override
  String get modRewards => 'Premios';

  @override
  String get modSettings => 'Ajustes y seguridad';

  @override
  String get modRules => 'Protocolos y contrato';

  @override
  String get modConsent => 'Consentimiento';

  @override
  String get modScenes => 'Escenas';

  @override
  String get modDiary => 'Diario';

  @override
  String get modCheckin => 'Check-in';

  @override
  String get modGear => 'Accesorios';

  @override
  String get modCalendar => 'Calendario';

  @override
  String get modChat => 'Chat y distancia';

  @override
  String get modDynamic => 'Nuestra dinámica';

  @override
  String get modProfile => 'Perfil de la mascota';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get comingSoonBody => 'Esta sección llegará en una próxima fase.';

  @override
  String get profilesTitle => 'Personas y perfiles';

  @override
  String get addPerson => 'Añadir persona';

  @override
  String get editPerson => 'Editar persona';

  @override
  String get personName => 'Nombre';

  @override
  String get personEmoji => 'Emoji';

  @override
  String get personRole => 'Rol';

  @override
  String get personPetName => 'Nombre en el rol (ej. Rex)';

  @override
  String get personSpecies => 'Especie (perro, gato, conejo, poni…)';

  @override
  String get personPronouns => 'Pronombres';

  @override
  String get personAddress => 'Cómo prefiere que le llamen';

  @override
  String get personTraits => 'Personalidad';

  @override
  String get personTreats => 'Gustos y premios';

  @override
  String get personAftercare => 'Cuidados después de jugar';

  @override
  String get personNotes => 'Notas';

  @override
  String get commaHint => 'Separadas por comas';

  @override
  String get removePersonTitle => '¿Eliminar a esta persona?';

  @override
  String get removePersonBody =>
      'Se borrarán también sus puntos y su historial. No se puede deshacer.';

  @override
  String get needOnePerson => 'Debe quedar al menos una persona.';

  @override
  String get diaryTitle => 'Diario';

  @override
  String get newEntry => 'Nueva nota';

  @override
  String get editEntry => 'Editar nota';

  @override
  String get entryTitleField => 'Título';

  @override
  String get entryTextField => 'Qué quieres recordar';

  @override
  String get entrySharedSwitch => 'Compartir con las demás personas';

  @override
  String get entrySharedHint => 'Si no, solo la ves tú.';

  @override
  String get tagPrivate => 'Privada';

  @override
  String get tagShared => 'Compartida';

  @override
  String get diaryEmpty => 'Aún no hay notas.';

  @override
  String get deleteEntryTitle => '¿Eliminar la nota?';

  @override
  String deleteItemTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get deleteItemBody => 'No se puede deshacer.';

  @override
  String get deleteThisTitle => '¿Eliminar esto?';

  @override
  String get checkinTitle => 'Check-in';

  @override
  String get checkinNew => '¿Cómo estás hoy?';

  @override
  String get moodLabel => 'Ánimo';

  @override
  String get energyLabel => 'Energía';

  @override
  String get headspaceLabel => 'Cómo te sientes por dentro';

  @override
  String get needsLabel => 'Qué necesitas';

  @override
  String get noteLabel => 'Algo más';

  @override
  String get hsCalm => 'Calma';

  @override
  String get hsPlayful => 'Juguetón/a';

  @override
  String get hsLow => 'Bajón';

  @override
  String get hsDeep => 'Muy dentro del rol';

  @override
  String get needCuddles => 'Mimos';

  @override
  String get needSpace => 'Espacio';

  @override
  String get needTalk => 'Hablar';

  @override
  String get needFood => 'Comer algo';

  @override
  String get needRest => 'Descansar';

  @override
  String get checkinEmpty => 'Aún no hay check-ins.';

  @override
  String get checkinSaved => 'Check-in guardado';

  @override
  String get checkinHistory => 'Historial';

  @override
  String get lowMoodNote =>
      'Si hoy no estás bien, puedes poner el semáforo en amarillo o rojo.';

  @override
  String get consentTitle => 'Consentimiento';

  @override
  String get consentIntro =>
      'Cada persona responde por sí misma. Un «no» siempre se respeta y se puede cambiar cuando quieras.';

  @override
  String get consentNo => 'No';

  @override
  String get consentMaybe => 'Quizá';

  @override
  String get consentYes => 'Sí';

  @override
  String get consentAddItem => 'Añadir tema';

  @override
  String get consentItemField => 'Tema o práctica';

  @override
  String get consentEmpty => 'Aún no hay temas. Añade los que queráis hablar.';

  @override
  String get consentSuggest => 'Añadir ideas básicas';

  @override
  String get consentStatusYes => 'Ambas partes: sí';

  @override
  String get consentStatusMaybe => 'Hay un «quizá»: hablarlo';

  @override
  String get consentStatusNo => 'Hay un «no»: no se hace';

  @override
  String get consentStatusPending => 'Falta responder';

  @override
  String get sugCollar => 'Collar';

  @override
  String get sugLeash => 'Correa';

  @override
  String get sugPetNames => 'Apodos de mascota';

  @override
  String get sugCrawling => 'Moverse a cuatro patas';

  @override
  String get sugHeadspace => 'Entrar en el rol de mascota';

  @override
  String get sugPhotos => 'Fotos o vídeos (solo para vosotros)';

  @override
  String get sugPublic => 'Juego en público discreto';

  @override
  String get sugTreats => 'Premios con comida';

  @override
  String get rulesTitle => 'Protocolos y contrato';

  @override
  String get rulesIntro =>
      'Acuerdos de vuestra dinámica. Si cambia el texto, hay que volver a aceptarlo.';

  @override
  String get newRule => 'Nuevo protocolo';

  @override
  String get editRule => 'Editar protocolo';

  @override
  String get ruleTitleField => 'Título';

  @override
  String get ruleTextField => 'Texto del acuerdo';

  @override
  String ruleVersion(int n) {
    return 'Versión $n';
  }

  @override
  String get ruleAccept => 'Aceptar';

  @override
  String get ruleAccepted => 'Aceptado';

  @override
  String ruleWaiting(String names) {
    return 'Falta aceptar: $names';
  }

  @override
  String get ruleEmpty =>
      'Aún no hay protocolos. Quien guía puede escribir el primero.';

  @override
  String get ruleHistory => 'Versiones anteriores';

  @override
  String get roleDom => 'Dom';

  @override
  String get roleSub => 'Sub';

  @override
  String get setupAreYou => '¿Eres Dom o sub?';

  @override
  String get setupDomTitleQ => '¿Cómo te gusta que te llamen?';

  @override
  String get titleMaster => 'Master';

  @override
  String get titleMistress => 'Mistress';

  @override
  String get titleDominant => 'Dominant';

  @override
  String get titleDominatrix => 'Dominatrix';

  @override
  String get titleDaddy => 'Daddy';

  @override
  String get titleMommy => 'Mommy';

  @override
  String get titleCustom => 'Otro…';

  @override
  String get titleCustomField => 'Tu término';

  @override
  String get setupSubKindQ => '¿Solo sub o mascota?';

  @override
  String get subOnly => 'Solo sub';

  @override
  String get subPet => 'Mascota';

  @override
  String get setupPetKindQ => '¿Qué mascota?';

  @override
  String get petPuppy => 'Puppy';

  @override
  String get petBunny => 'Bunny';

  @override
  String get petKitty => 'Kitty';

  @override
  String get setupNickname => 'Nombre en el rol (opcional)';

  @override
  String get setupMorePeople =>
      'Tu pareja se unirá desde su propia cuenta con un código de invitación.';

  @override
  String get personTitle => 'Título (Master, Daddy, Puppy…)';

  @override
  String get errNotAgreed => 'Esta consecuencia no está aceptada de antemano.';

  @override
  String get tabIdeas => 'Ideas';

  @override
  String get ideasIntro =>
      'Ideas para inspiraros. Tocad una para añadirla y ajustadla a vuestro gusto.';

  @override
  String get addIdea => 'Añadir';

  @override
  String get suggestReward => 'Sugerir premio';

  @override
  String get rewardSuggested => 'Sugerencia enviada';

  @override
  String get tabSuggestions => 'Sugerencias';

  @override
  String get notesTitle => 'Comentarios';

  @override
  String get addNote => 'Añadir comentario';

  @override
  String get noteField => 'Comentario';

  @override
  String get noNotes => 'Sin comentarios aún.';

  @override
  String get modConsequences => 'Consecuencias';

  @override
  String get consIntro =>
      'Correcciones pactadas de antemano. Solo se aplican si la persona las aceptó, y nunca durante una pausa.';

  @override
  String get newConsequence => 'Nueva consecuencia';

  @override
  String get suggestConsequence => 'Sugerir consecuencia';

  @override
  String get consTitleField => 'En qué consiste';

  @override
  String get consDescField => 'Detalles';

  @override
  String get consPenaltyField => 'Descuento de puntos (0 = ninguno)';

  @override
  String get consIntensityField => 'Intensidad';

  @override
  String get intensity1 => 'Suave';

  @override
  String get intensity2 => 'Media';

  @override
  String get intensity3 => 'Fuerte';

  @override
  String get consAgree => 'Aceptar de antemano';

  @override
  String get consRevoke => 'Retirar aceptación';

  @override
  String get consWaiting => 'Sin aceptar aún';

  @override
  String get consApply => 'Aplicar';

  @override
  String get consApplied => 'Consecuencia aplicada';

  @override
  String get consApplyConfirmTitle => '¿Aplicar esta consecuencia?';

  @override
  String get consApplyConfirmBody =>
      'Confirmad que ahora ambos estáis bien y de acuerdo.';

  @override
  String get consEmpty =>
      'Aún no hay consecuencias. Quien guía puede crear la primera o elegir una idea.';

  @override
  String get tabAgreed => 'Pactadas';

  @override
  String consSuggested(String name) {
    return 'Sugerida por $name';
  }

  @override
  String get tipReward01 => 'Masaje o mimos de 15 minutos';

  @override
  String get tipCons01 => 'Sin postre esta noche';

  @override
  String get tipReward02 => 'Elegir la cena';

  @override
  String get tipCons02 => 'Acostarse 30 minutos antes';

  @override
  String get tipReward03 => 'Día sin tareas obligatorias';

  @override
  String get tipCons03 => 'Una tarea extra de la casa';

  @override
  String get tipReward04 => 'Noche de película a su elección';

  @override
  String get tipCons04 => 'Escribir una frase de reflexión';

  @override
  String get tipReward05 => 'Paseo especial por un lugar nuevo';

  @override
  String get tipCons05 => 'Pausa tranquila de 5 minutos';

  @override
  String get tipReward06 => 'Su premio favorito';

  @override
  String get tipCons06 => 'Sin elegir la película';

  @override
  String get tipReward07 => 'Sesión de cepillado y relax';

  @override
  String get tipCons07 => 'Un día sin su juego favorito';

  @override
  String get tipReward08 => 'Un detalle o juguete nuevo';

  @override
  String get tipCons08 => 'Conversación sobre lo ocurrido';

  @override
  String get tipReward09 => 'Desayuno en la cama';

  @override
  String get tipCons09 => 'Sin mimos hasta la noche';

  @override
  String get tipReward10 => 'Elegir la música del día';

  @override
  String get tipCons10 => 'Perder un pequeño privilegio por un día';

  @override
  String get gearTitle => 'Accesorios';

  @override
  String get newGear => 'Nuevo accesorio';

  @override
  String get editGear => 'Editar accesorio';

  @override
  String get gearName => 'Nombre';

  @override
  String get gearType => 'Tipo';

  @override
  String get gearNotes => 'Notas';

  @override
  String get gearOwner => 'De quién es';

  @override
  String get gearNobody => 'De nadie en concreto';

  @override
  String get gearNeverCleaned => 'Sin limpiar aún';

  @override
  String get gearMarkCleaned => 'Marcar limpio';

  @override
  String get gearNeedsCleaning => 'Toca limpiar';

  @override
  String get gearClean => 'Limpio';

  @override
  String get gearEmpty => 'Aún no hay accesorios.';

  @override
  String get gearFavorite => 'Favorito';

  @override
  String get gtCollar => 'Collar';

  @override
  String get gtLeash => 'Correa';

  @override
  String get gtEars => 'Orejas';

  @override
  String get gtTail => 'Cola';

  @override
  String get gtMask => 'Máscara';

  @override
  String get gtBed => 'Cama';

  @override
  String get gtToy => 'Juguete';

  @override
  String get gtBowl => 'Cuenco';

  @override
  String get gtOther => 'Otro';

  @override
  String get scenesTitle => 'Escenas';

  @override
  String get newScene => 'Nueva escena';

  @override
  String get editScene => 'Editar escena';

  @override
  String get sceneTitleField => 'Título';

  @override
  String get sceneDateField => 'Fecha';

  @override
  String get sceneParticipants => 'Quién participa';

  @override
  String get scenePlanField => 'Plan';

  @override
  String get sceneAftercareField => 'Cuidados posteriores previstos';

  @override
  String get statusPlanned => 'Planificada';

  @override
  String get statusDone => 'Hecha';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get sceneMarkDone => 'Marcar como hecha';

  @override
  String get sceneRatingField => 'Valoración (0 a 5)';

  @override
  String get sceneLogField => 'Cómo fue';

  @override
  String get sceneAftercareDone => 'Cuidados posteriores hechos';

  @override
  String get sceneEmpty => 'Aún no hay escenas.';

  @override
  String get sceneUpcoming => 'Próximas';

  @override
  String get scenePast => 'Pasadas';

  @override
  String get sceneCancel => 'Cancelar escena';

  @override
  String sceneRatingOf(int n) {
    return 'Valoración $n de 5';
  }

  @override
  String get sceneCancelTitle => '¿Cancelar esta escena?';

  @override
  String get sceneCancelBody => 'Quedará marcada como cancelada.';

  @override
  String get sceneSafetyNote =>
      'Antes de empezar, repasad el consentimiento y la palabra de seguridad.';

  @override
  String get calendarTitle => 'Calendario';

  @override
  String get calendarNoEvents => 'Nada para este día.';

  @override
  String get calendarScenes => 'Escenas';

  @override
  String get calendarTasks => 'Tareas puntuales';

  @override
  String get authTitle => 'Entra a YouAndMe';

  @override
  String get authSubtitle =>
      'Necesitas una cuenta para usar la app y compartirla con tu pareja.';

  @override
  String get tabSignIn => 'Entrar';

  @override
  String get tabSignUp => 'Crear cuenta';

  @override
  String get emailField => 'Correo';

  @override
  String get passwordField => 'Contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get passwordHint => 'Mínimo 8 caracteres';

  @override
  String get signInButton => 'Entrar';

  @override
  String get signUpButton => 'Crear cuenta';

  @override
  String get googleButton => 'Continuar con Google';

  @override
  String get orDivider => 'o';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get resetSent => 'Te enviamos un correo para cambiar la contraseña.';

  @override
  String get confirmEmailSent =>
      'Revisa tu correo y confirma la cuenta para entrar.';

  @override
  String get ageCheck => 'Tengo 18 años o más';

  @override
  String get ageRequired => 'Debes ser mayor de 18 años.';

  @override
  String get errInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get errEmailNotConfirmed => 'Confirma tu correo antes de entrar.';

  @override
  String get errWeakPassword => 'La contraseña es demasiado débil.';

  @override
  String get errAlreadyRegistered => 'Ese correo ya tiene una cuenta.';

  @override
  String get errNetwork => 'Sin conexión con el servidor. Inténtalo de nuevo.';

  @override
  String get errUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get accountTitle => 'Cuenta';

  @override
  String signedInAs(String email) {
    return 'Sesión iniciada como $email';
  }

  @override
  String get emailInvalid => 'Escribe un correo válido.';

  @override
  String get passwordShort => 'La contraseña necesita al menos 8 caracteres.';

  @override
  String get setupModeCreate => 'Crear nuestra dinámica';

  @override
  String get setupModeJoin => 'Unirme con un código';

  @override
  String get joinCodeField => 'Código de invitación';

  @override
  String get joinCodeHelp =>
      'Te lo da tu pareja desde Ajustes → Invitar a tu pareja.';

  @override
  String get joinCodeMissing => 'Escribe el código de invitación.';

  @override
  String get errInviteInvalid =>
      'El código no es válido o ha caducado. Pide uno nuevo a tu pareja.';

  @override
  String get dynamicSection => 'Dinámica';

  @override
  String get dynamicLinked => 'Vinculada a tu cuenta';

  @override
  String get inviteTitle => 'Invitar a tu pareja';

  @override
  String get inviteSubtitle =>
      'Crea un código de un solo uso, válido 48 horas.';

  @override
  String get inviteRoleQ => '¿Qué será tu pareja?';

  @override
  String get inviteCreate => 'Crear código';

  @override
  String get inviteCodeTitle => 'Código de invitación';

  @override
  String get inviteCodeBody =>
      'Dáselo a tu pareja. Debe crear su cuenta, elegir «Unirme con un código» y escribirlo. Caduca en 48 horas y solo sirve una vez.';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get codeCopied => 'Código copiado';

  @override
  String get linkTitle => 'Vincular a tu cuenta';

  @override
  String get linkSubtitle =>
      'Guarda esta dinámica en tu cuenta para poder invitar a tu pareja.';

  @override
  String get syncTitle => 'Sincronización';

  @override
  String get syncIdle => 'Sincronizado';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String get syncOffline => 'Sin conexión: se enviará al volver';

  @override
  String get syncError => 'No se pudo sincronizar';

  @override
  String get syncDisabled => 'Vincula la dinámica para sincronizar';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String syncLast(String time) {
    return 'Última vez: $time';
  }

  @override
  String syncRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios no se aceptaron por permisos',
      one: 'Un cambio no se aceptó por permisos',
    );
    return '$_temp0';
  }

  @override
  String get fontTitle => 'Tipografía';

  @override
  String get fontDefault => 'Normal';

  @override
  String get fontPixel => 'Pixel (retro)';

  @override
  String get textSizeTitle => 'Tamaño del texto';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeXLarge => 'Muy grande';

  @override
  String get fontPixelNote =>
      'La letra pixel no trae tildes ni ñ: esas letras se ven con la tipografía normal.';

  @override
  String restoreTitle(String name) {
    return 'Ya tienes la dinámica «$name»';
  }

  @override
  String get restoreBody =>
      'Esta cuenta ya pertenece a una dinámica. Recupérala para traer aquí todos vuestros datos.';

  @override
  String get restoreAction => 'Recuperar mi dinámica';

  @override
  String get syncLive => 'En vivo';

  @override
  String get dangerZone => 'Zona de peligro';

  @override
  String get deleteAccountTitle => 'Borrar mi cuenta';

  @override
  String get deleteAccountHint =>
      'Elimina tu cuenta y los datos de este dispositivo. No se puede deshacer.';

  @override
  String get deleteAccountBody =>
      'Se borrará tu cuenta para siempre y tus notas privadas del diario. Si tu pareja sigue en la dinámica, ella conserva lo compartido y la dinámica continúa; si estabas solo, la dinámica se elimina entera. Antes puedes copiar tus datos en «Copiar copia de seguridad».';

  @override
  String get deleteAccountAction => 'Borrar para siempre';

  @override
  String deleteAccountType(String email) {
    return 'Para confirmar, escribe tu correo: $email';
  }

  @override
  String get taskDeadline => 'Hora límite';

  @override
  String get taskDeadlineHint => 'Sin hora límite';

  @override
  String get dueToday => 'Para hoy';

  @override
  String get dueTomorrow => 'Para mañana';

  @override
  String dueOnDate(String date) {
    return 'Para el $date';
  }

  @override
  String dueWasDate(String date) {
    return 'Venció el $date';
  }

  @override
  String get taskRequiresPhoto => 'Pedir foto como prueba';

  @override
  String get taskRequiresPhotoHint =>
      'Se envía cifrada, se borra en 24 horas y tú la apruebas.';

  @override
  String get tagPhoto => 'Pide foto';

  @override
  String get proofTake => 'Hacer la foto de prueba';

  @override
  String get proofSendTitle => '¿Enviar esta foto?';

  @override
  String get proofPrivacyNote =>
      'Va cifrada: solo la pueden abrir vuestros dispositivos. Se borra en 24 horas y la app no la guarda en la galería. Aun así, quien la ve podría hacer una captura.';

  @override
  String get proofSend => 'Enviar';

  @override
  String get proofSending => 'Cifrando y enviando…';

  @override
  String get proofSent => 'Foto enviada, pendiente de revisión';

  @override
  String get proofSendError => 'No se pudo enviar. Revisa tu conexión.';

  @override
  String get proofCameraError => 'No se pudo abrir la cámara';

  @override
  String get proofNoRecipient =>
      'Tu pareja tiene que abrir primero la app actualizada (con conexión) para poder recibir fotos.';

  @override
  String get proofView => 'Ver foto';

  @override
  String get proofDelete => 'Borrar foto';

  @override
  String get proofClose => 'Cerrar';

  @override
  String get proofGone => 'Foto borrada o caducada';

  @override
  String get proofNotForDevice =>
      'Este móvil no puede abrir esta foto. Suele pasar si se envió antes de instalar o reinstalar la app aquí. Pide que la envíen otra vez.';

  @override
  String get proofLoadError => 'No se pudo cargar la foto';

  @override
  String get pushTitle => 'Avisos en este móvil';

  @override
  String get pushSubtitle =>
      'Mensajes, tareas nuevas y cosas por revisar. El aviso nunca muestra el contenido.';

  @override
  String get pushFailed =>
      'No se pudieron activar. Revisa el permiso de notificaciones y la conexión.';

  @override
  String get rewardEmoji => 'Emoji';

  @override
  String get rewardEmojiOther => 'O escribe cualquier otro';

  @override
  String get editReward => 'Editar premio';

  @override
  String get editConsequence => 'Editar consecuencia';

  @override
  String get consAgreeAgain => 'Como cambió, tiene que volver a aceptarse.';

  @override
  String taskUntil(String time) {
    return 'Hasta las $time';
  }

  @override
  String taskOverdue(String time) {
    return 'Venció a las $time';
  }

  @override
  String get clear => 'Quitar';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatHint => 'Escribe un mensaje';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatEmpty =>
      'Aún no hay mensajes. Escribid aquí cuando no estéis juntos.';

  @override
  String get chatToday => 'Hoy';

  @override
  String get chatYesterday => 'Ayer';

  @override
  String get chatDeleteTitle => '¿Borrar este mensaje?';

  @override
  String get chatDeleteBody => 'Se borra para todas las personas del grupo.';

  @override
  String get reminderChannel => 'Recordatorios de tareas';

  @override
  String get reminderBeforeTitle => 'Tarea por vencer';

  @override
  String reminderBeforeGeneric(String when) {
    return 'Una tarea vence en $when.';
  }

  @override
  String reminderBeforeNamed(String task, String time) {
    return '«$task» vence a las $time.';
  }

  @override
  String get reminderDailyTitle => 'Tus tareas de hoy';

  @override
  String reminderDaily(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hoy tienes $n tareas pendientes.',
      one: 'Hoy tienes 1 tarea pendiente.',
    );
    return '$_temp0';
  }

  @override
  String reminderMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String reminderHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String get remindersTitle => 'Recordatorios de tareas';

  @override
  String get remindersSubtitle =>
      'Avisos en este móvil para que no se te pasen. Cada persona elige los suyos.';

  @override
  String get remindersDenied =>
      'Activa los avisos de YouAndMe en los ajustes del móvil.';

  @override
  String get remindersBefore => 'Antes de la hora límite';

  @override
  String get remindersBeforeHow => 'Avisar con esta antelación:';

  @override
  String get remindersDaily => 'Resumen del día';

  @override
  String remindersDailyAt(String time) {
    return 'A las $time';
  }

  @override
  String get remindersNames =>
      'Los nombres de las tareas solo salen si activas «Mostrar nombres y notas» en Widgets.';
}
