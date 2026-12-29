import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/main_tab.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/notifiers/daily_reward_notifiers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/providers/notification_providers.dart';
import 'package:tempo/providers/settings_providers.dart';
import 'package:tempo/screens/home_screen.dart';
import 'package:tempo/screens/plan_screen.dart';
import 'package:tempo/services/notification_service.dart';
import 'package:tempo/widgets/app_top_bar.dart';
import 'package:tempo/widgets/daily_reward_celebration_dialog.dart';
import 'package:tempo/widgets/notification_bell_button.dart';

import 'dart:async';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  final _homeNavigatorKey = GlobalKey<NavigatorState>();
  final _planNavigatorKey = GlobalKey<NavigatorState>();

  bool _isNotificationsDialogOpen = false;

  late final NotificationService _notificationService;

  @override
  void initState() {
    super.initState();

    _notificationService = ref.read(notificationServiceProvider);
    _notificationService.onNotificationTap = _openNotificationsFromNotification;

    if (_notificationService.consumePendingNotificationTap()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_openNotificationsFromNotification());
        }
      });
    }
  }

  Future<void> _openNotificationsFromNotification() async {
    if (!mounted || _isNotificationsDialogOpen) return;

    _isNotificationsDialogOpen = true;

    try {
      ref.invalidate(dueNotificationSyncProvider);

      try {
        await ref.read(dueNotificationSyncProvider.future);
      } catch (error, stackTrace) {
        debugPrintStack(stackTrace: stackTrace);
      }

      if (!mounted) return;

      await showNotificationsDialog(context);
    } finally {
      _isNotificationsDialogOpen = false;
    }
  }

  @override
  void dispose() {
    _notificationService.onNotificationTap = null;
    super.dispose();
  }

  Widget _buildTabNavigator({
    required GlobalKey<NavigatorState> navigatorKey,
    required Widget screen,
    required bool enabled,
  }) {
    return NavigatorPopHandler<void>(
      enabled: enabled,
      onPopWithResult: (_) {
        navigatorKey.currentState?.pop();
      },
      child: Navigator(
        key: navigatorKey,
        onGenerateRoute: (settings) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => screen,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final selectedTab = ref.watch(selectedMainTabProvider);

    ref.listen<bool>(dailyRewardCelebrationProvider, (previous, next) {
      if (next != true) return;

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => DailyRewardCelebrationDialog(l10n: l10n),
      ).then((_) {
        ref.read(dailyRewardCelebrationProvider.notifier).clear();
      });
    });

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const AppTopBar(),
      body: IndexedStack(
        index: selectedTab == MainTab.plan ? 1 : 0,
        children: [
          _buildTabNavigator(
            navigatorKey: _homeNavigatorKey,
            screen: const HomeScreen(),
            enabled: selectedTab == MainTab.habit,
          ),
          _buildTabNavigator(
            navigatorKey: _planNavigatorKey,
            screen: const PlanScreen(),
            enabled: selectedTab == MainTab.plan,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab == MainTab.plan ? 1 : 0,
        backgroundColor: colors.surface,
        surfaceTintColor: colors.surfaceTint,
        elevation: 0,
        indicatorColor: colors.primaryContainer,
        shadowColor: colors.shadow,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          if (selectedTab == MainTab.habit) {
            _homeNavigatorKey.currentState?.popUntil((route) => route.isFirst);
          } else if (selectedTab == MainTab.plan) {
            _planNavigatorKey.currentState?.popUntil((route) => route.isFirst);
          }

          final nextTab = index == 0 ? MainTab.habit : MainTab.plan;

          ref.read(selectedMainTabProvider.notifier).select(nextTab);
        },
        destinations: [
          NavigationDestination(
            icon: Icon(
              Icons.track_changes_outlined,
              color: colors.onSurfaceVariant,
            ),
            selectedIcon: Icon(
              Icons.track_changes_rounded,
              color: colors.onPrimaryContainer,
            ),
            label: l10n.navHabits,
          ),
          NavigationDestination(
            icon: Icon(
              Icons.calendar_month_outlined,
              color: colors.onSurfaceVariant,
            ),
            selectedIcon: Icon(
              Icons.calendar_month_rounded,
              color: colors.onPrimaryContainer,
            ),
            label: l10n.navPlan,
          ),
        ],
      ),
    );
  }
}
