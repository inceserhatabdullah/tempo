import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/main_tab.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/notifiers/daily_reward_notifiers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/screens/home_screen.dart';
import 'package:tempo/screens/plan_screen.dart';
import 'package:tempo/screens/settings_screen.dart';
import 'package:tempo/widgets/daily_reward_celebration_dialog.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  final _homeNavigatorKey = GlobalKey<NavigatorState>();
  final _planNavigatorKey = GlobalKey<NavigatorState>();
  final _settingsNavigatorKey = GlobalKey<NavigatorState>();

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
      body: IndexedStack(
        index: selectedTab.index,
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
          _buildTabNavigator(
            navigatorKey: _settingsNavigatorKey,
            screen: const SettingsScreen(),
            enabled: selectedTab == MainTab.settings,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab == MainTab.plan ? 1 : 0,
        onDestinationSelected: (index) {
          if (selectedTab == MainTab.habit) {
            _homeNavigatorKey.currentState?.popUntil((route) => route.isFirst);
          } else if (selectedTab == MainTab.plan) {
            _planNavigatorKey.currentState?.popUntil((route) => route.isFirst);
          } else if (selectedTab == MainTab.settings) {
            _settingsNavigatorKey.currentState?.popUntil(
              (route) => route.isFirst,
            );
          }

          final nextTab = index == 0 ? MainTab.habit : MainTab.plan;

          ref.read(selectedMainTabProvider.notifier).select(nextTab);
        },
        indicatorColor: Theme.of(context).colorScheme.primary
            .withValues(alpha: 0.25),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.track_changes_outlined),
            selectedIcon: const Icon(Icons.track_changes_rounded),
            label: l10n.navHabits,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month_rounded),
            label: l10n.navPlan,
          ),
        ],
      ),
    );
  }
}
