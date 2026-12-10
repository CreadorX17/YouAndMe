import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'Controllers/app_controller.dart';
import 'Controllers/auth_controller.dart';
import 'Navigation/app_router.dart';
import 'Navigation/web_frame.dart';
import 'Services/biometric_service.dart';
import 'Services/dynamics_service.dart';
import 'Services/home_widgets.dart';
import 'Services/proof_service.dart';
import 'Services/push_service.dart';
import 'Services/reminders.dart';
import 'Services/sync_engine.dart';
import 'Services/task_image_service.dart';
import 'Screens/lock_screen.dart';
import 'Theme/app_theme.dart';
import 'l10n/app_localizations.dart';

class YouAndMeApp extends StatefulWidget {
  const YouAndMeApp({super.key, required this.controller, required this.auth, required this.dynamics, required this.sync, this.images, this.proofs, this.push, this.biometrics, this.homeWidgets, this.reminders, this.watchDeadlines = false});
  final AppController controller;
  final AuthController auth;
  final DynamicsService dynamics;
  final SyncEngine sync;
  final TaskImageService? images;
  final ProofKit? proofs;
  final PushService? push;
  final BiometricService? biometrics;
  final HomeWidgets? homeWidgets;
  final ReminderScheduler? reminders;

  /// Revisa cada medio minuto si venció algún plazo con hora límite (las pruebas lo dejan apagado).
  final bool watchDeadlines;

  @override
  State<YouAndMeApp> createState() => _YouAndMeAppState();
}

class _YouAndMeAppState extends State<YouAndMeApp> with WidgetsBindingObserver {
  late final GoRouter _router = buildRouter(widget.controller, widget.auth);
  Timer? _deadlineTimer;
  late final ProofKit _proofs = widget.proofs ?? ProofKit(OfflineProofStorage());

  late final PushService _push = widget.push ?? NoPushService();
  late final BiometricService _biometrics = widget.biometrics ?? NoBiometricService();
  String _pushRegistered = '';

  late final HomeWidgets _widgets = widget.homeWidgets ?? NoHomeWidgets();
  bool _widgetsQueued = false;
  Map<String, String> _widgetsShown = const {};

  late final ReminderScheduler _reminders = widget.reminders ?? NoReminderScheduler();
  List<Reminder>? _remindersShown;
  bool _remindersQueued = false;

  /// Deja programados los avisos de tareas de las próximas horas; solo se reprograma si cambian.
  void _refreshReminders() {
    if (!_reminders.available || _remindersQueued) return;
    _remindersQueued = true;
    scheduleMicrotask(() {
      _remindersQueued = false;
      if (!mounted) return;
      final c = widget.controller;
      final code = c.localeCode ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      final l = lookupAppLocalizations(Locale(code == 'es' ? 'es' : 'en'));
      final items = widget.auth.signedIn ? upcomingReminders(c, l) : const <Reminder>[];
      if (_remindersShown != null && listEquals(items, _remindersShown)) return;
      _remindersShown = items;
      unawaited(_reminders.schedule(items, l.reminderChannel));
    });
  }

  /// Varios cambios seguidos se pintan una sola vez.
  void _refreshWidgets() {
    if (!_widgets.available || _widgetsQueued) return;
    _widgetsQueued = true;
    scheduleMicrotask(() {
      _widgetsQueued = false;
      if (!mounted) return;
      final c = widget.controller;
      final code = c.localeCode ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      final l = lookupAppLocalizations(Locale(code == 'es' ? 'es' : 'en'));
      final data = widgetData(c, l, signedIn: widget.auth.signedIn);
      if (mapEquals(data, _widgetsShown)) return;
      _widgetsShown = data;
      unawaited(_widgets.update(data));
    });
  }

  /// Android pide poner los widgets al día con la app en segundo plano: se sincroniza y se vuelve a pintar.
  Future<void> _refreshInBackground() async {
    await widget.sync.syncNow();
    if (!mounted) return;
    _widgetsShown = const {};
    _remindersShown = null;
    _refreshWidgets();
    _refreshReminders();
  }

  /// Abre la pantalla del widget que se tocó.
  void _openFromWidget(String route) {
    if (!isWidgetRoute(route)) return;
    route == Routes.tasks ? _router.go(route) : _router.push(route);
  }

  /// Mantiene el registro de avisos al día (dinámica o idioma nuevos), si se activaron.
  void _refreshPush() {
    final s = widget.controller.settings;
    if (!_push.available || !s.push || s.dynamicId.isEmpty) {
      _pushRegistered = '';
      return;
    }
    final locale = widget.controller.localeCode ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final wanted = '${s.dynamicId}:$locale';
    if (wanted == _pushRegistered) return;
    _pushRegistered = wanted;
    unawaited(_push.enable(s.dynamicId, locale));
  }

  /// Publica la clave de este dispositivo en cuanto hay pareja.
  void _publishKey() {
    if (widget.proofs != null) unawaited(_proofs.publishKey(widget.controller));
  }

  void _cleanProofs() {
    widget.controller.purgeExpiredProofs();
    final id = widget.controller.settings.dynamicId;
    if (id.isNotEmpty) unawaited(_proofs.storage.purge(id));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final images = widget.images;
    if (images != null) widget.controller.onImageOrphaned = images.remove;
    widget.sync.start();
    widget.controller.addListener(_publishKey);
    widget.controller.addListener(_refreshPush);
    widget.controller.addListener(_refreshWidgets);
    widget.controller.addListener(_refreshReminders);
    widget.auth.addListener(_refreshWidgets);
    widget.auth.addListener(_refreshReminders);
    _widgets.onOpen = _openFromWidget;
    _widgets.onRefresh = _refreshInBackground;
    unawaited(_widgets.takeLaunch().then((route) {
      if (route != null && mounted) WidgetsBinding.instance.addPostFrameCallback((_) => _openFromWidget(route));
    }));
    _refreshWidgets();
    _refreshReminders();
    _refreshPush();
    _publishKey();
    _cleanProofs();
    if (widget.watchDeadlines) {
      _deadlineTimer = Timer.periodic(const Duration(seconds: 30), (_) => widget.controller.processMissed());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _deadlineTimer?.cancel();
    widget.controller.removeListener(_publishKey);
    widget.controller.removeListener(_refreshPush);
    widget.controller.removeListener(_refreshWidgets);
    widget.controller.removeListener(_refreshReminders);
    widget.auth.removeListener(_refreshWidgets);
    widget.auth.removeListener(_refreshReminders);
    _widgets.onOpen = null;
    _widgets.onRefresh = null;
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = widget.controller;
    if (state == AppLifecycleState.paused) c.lockNow();
    if (state == AppLifecycleState.resumed) {
      c.processMissed();
      _refreshWidgets(); // puede haber cambiado el día
      _refreshReminders();
      _cleanProofs();
      widget.sync.syncNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.controller),
        ChangeNotifierProvider.value(value: widget.auth),
        Provider<DynamicsService>.value(value: widget.dynamics),
        Provider<TaskImageService>.value(value: widget.images ?? OfflineTaskImageService()),
        ChangeNotifierProvider.value(value: widget.sync),
        Provider<ProofKit>.value(value: _proofs),
        Provider<PushService>.value(value: _push),
        Provider<BiometricService>.value(value: _biometrics),
        Provider<HomeWidgets>.value(value: _widgets),
        Provider<ReminderScheduler>.value(value: _reminders),
      ],
      child: Consumer<AppController>(builder: (context, c, _) {
        final seed = c.settings.seed;
        final code = c.localeCode;
        return MaterialApp.router(
          onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          theme: AppTheme.build(seed, Brightness.light, font: c.settings.fontStyle),
          darkTheme: AppTheme.build(seed, Brightness.dark, font: c.settings.fontStyle),
          themeMode: AppTheme.mode(c.settings.themeMode),
          locale: code == null ? null : Locale(code),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            // Tamaño de texto de la app, además del que ya pide el sistema.
            final mq = MediaQuery.of(context);
            final extra = switch (c.settings.textSize) { 'large' => 1.15, 'xlarge' => 1.3, _ => 1.0 };
            // La app sigue viva bajo el bloqueo (oculta y sin foco): así no se pierde lo que se estaba haciendo.
            final body = Stack(fit: StackFit.expand, children: [
              Offstage(
                offstage: c.locked,
                child: ExcludeFocus(
                  excluding: c.locked,
                  child: WebFrame(router: _router, child: child ?? const SizedBox.shrink()),
                ),
              ),
              if (c.locked) const LockScreen(),
            ]);
            if (extra == 1.0) return body;
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(mq.textScaler.scale(1) * extra)),
              child: body,
            );
          },
        );
      }),
    );
  }
}
