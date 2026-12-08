import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../Controllers/app_controller.dart';
import '../Controllers/auth_controller.dart';
import '../Screens/auth_screen.dart';
import '../Screens/calendar_screen.dart';
import '../Screens/chat_screen.dart';
import '../Screens/checkin_screen.dart';
import '../Screens/consent_screen.dart';
import '../Screens/consequences_screen.dart';
import '../Screens/diary_screen.dart';
import '../Screens/gear_screen.dart';
import '../Screens/home_screen.dart';
import '../Screens/more_screen.dart';
import '../Screens/profiles_screen.dart';
import '../Screens/rewards_screen.dart';
import '../Screens/rules_screen.dart';
import '../Screens/safety_screen.dart';
import '../Screens/scenes_screen.dart';
import '../Screens/setup_screen.dart';
import '../Screens/settings_screen.dart';
import '../Screens/soon_screen.dart';
import '../Screens/summary_screen.dart';
import '../Screens/tasks_screen.dart';
import '../Screens/training_screen.dart';
import '../Screens/widgets_screen.dart';
import '../Widgets/narrow.dart';
import 'app_shell.dart';

abstract final class Routes {
  static const auth = '/auth';
  static const setup = '/setup';
  static const home = '/home';
  static const tasks = '/tasks';
  static const train = '/train';
  static const more = '/more';
  static const summary = '/summary';
  static const rewards = '/rewards';
  static const settings = '/settings';
  static const safety = '/safety';
  static const profiles = '/profiles';
  static const diary = '/diary';
  static const consent = '/consent';
  static const gear = '/gear';
  static const scenes = '/scenes';
  static const calendar = '/calendar';
  static const consequences = '/consequences';
  static const rules = '/rules';
  static const checkin = '/checkin';
  static const chat = '/chat';
  static const widgets = '/widgets';
  static String soon(String id) => '/soon/$id';
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter buildRouter(AppController app, AuthController auth) => GoRouter(
      navigatorKey: _rootKey,
      initialLocation: Routes.home,
      refreshListenable: Listenable.merge([app, auth]),
      redirect: (context, state) {
        final onAuth = state.matchedLocation == Routes.auth;
        if (!auth.signedIn) return onAuth ? null : Routes.auth;
        final onSetup = state.matchedLocation == Routes.setup;
        if (app.needsSetup) return onSetup ? null : Routes.setup;
        if (onSetup || onAuth) return Routes.home;
        return null;
      },
      routes: [
        GoRoute(path: Routes.auth, builder: (_, _) => const AuthScreen()),
        GoRoute(path: Routes.setup, builder: (_, _) => const SetupScreen()),
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => AppShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())]),
            StatefulShellBranch(routes: [GoRoute(path: Routes.tasks, builder: (_, _) => const TasksScreen())]),
            StatefulShellBranch(routes: [GoRoute(path: Routes.train, builder: (_, _) => const TrainingScreen())]),
            StatefulShellBranch(routes: [GoRoute(path: Routes.more, builder: (_, _) => const MoreScreen())]),
          ],
        ),
        GoRoute(path: Routes.summary, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: SummaryScreen())),
        GoRoute(path: Routes.rewards, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: RewardsScreen())),
        GoRoute(path: Routes.settings, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: SettingsScreen())),
        GoRoute(path: Routes.safety, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: SafetyScreen())),
        GoRoute(path: Routes.profiles, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: ProfilesScreen())),
        GoRoute(path: Routes.diary, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: DiaryScreen())),
        GoRoute(path: Routes.consent, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: ConsentScreen())),
        GoRoute(path: Routes.rules, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: RulesScreen())),
        GoRoute(path: Routes.consequences, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: ConsequencesScreen())),
        GoRoute(path: Routes.gear, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: GearScreen())),
        GoRoute(path: Routes.scenes, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: ScenesScreen())),
        GoRoute(path: Routes.calendar, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: CalendarScreen())),
        GoRoute(path: Routes.checkin, parentNavigatorKey: _rootKey, builder: (_, s) =>
            Narrow(child: CheckinScreen(quickMood: int.tryParse(s.uri.queryParameters['mood'] ?? '')))),
        GoRoute(path: Routes.widgets, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: WidgetsScreen())),
        GoRoute(path: Routes.chat, parentNavigatorKey: _rootKey, builder: (_, _) => const Narrow(child: ChatScreen())),
        GoRoute(
          path: '/soon/:id',
          parentNavigatorKey: _rootKey,
          builder: (_, s) => Narrow(child: SoonScreen(moduleId: s.pathParameters['id'] ?? '')),
        ),
      ],
    );
