import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/main_tab.dart';
import 'package:tempo/functions/date_key.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/notifiers/daily_reward_notifiers.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/providers/notification_providers.dart';
import 'package:tempo/providers/settings_providers.dart';
import 'package:tempo/screens/home_screen.dart';
import 'package:tempo/screens/plan_screen.dart';
import 'package:tempo/services/notification_service.dart';
import 'package:tempo/widgets/add_habit_sheet.dart';
import 'package:tempo/widgets/add_plan_sheet.dart';
import 'package:tempo/widgets/app_top_bar.dart';
import 'package:tempo/widgets/daily_reward_celebration_dialog.dart';
import 'package:tempo/widgets/notification_bell_button.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  final _homeNavigatorKey = GlobalKey<NavigatorState>();
  final _planNavigatorKey = GlobalKey<NavigatorState>();

  late final NotificationService _notificationService;

  bool _isNotificationsDialogOpen = false;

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

  @override
  void dispose() {
    _notificationService.onNotificationTap = null;
    super.dispose();
  }

  void _onAddPressed() {
    final selectedTab = ref.read(selectedMainTabProvider);

    if (selectedTab == MainTab.habit) {
      showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) {
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: 440,
              height: MediaQuery.sizeOf(dialogContext).height * 0.78,
              child: const AddHabitSheet(),
            ),
          );
        },
      );
      return;
    }

    final selectedDate = ref.read(selectedPlanDateProvider);

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 440,
            height: MediaQuery.sizeOf(dialogContext).height * 0.78,
            child: AddPlanSheet(dateKey: dateKeyof(selectedDate)),
          ),
        );
      },
    );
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

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 76,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: isSelected ? colors.primary : colors.onSurfaceVariant,
                size: 25,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? colors.primary : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectTab(MainTab tab) {
    final navigatorKey = tab == MainTab.habit
        ? _homeNavigatorKey
        : _planNavigatorKey;

    navigatorKey.currentState?.popUntil((route) => route.isFirst);

    ref.read(selectedMainTabProvider.notifier).select(tab);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final selectedTab = ref.watch(selectedMainTabProvider);

    ref.listen<bool>(dailyRewardCelebrationProvider, (previous, next) {
      if (next != true) return;

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => DailyRewardCelebrationDialog(l10n: l10n),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddPressed,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        height: 76,
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: colors.shadow,
        notchMargin: 8,
        shape: const CircularNotchedRectangle(),
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            _buildNavItem(
              context: context,
              icon: Icons.track_changes_outlined,
              selectedIcon: Icons.track_changes_rounded,
              label: l10n.navHabits,
              isSelected: selectedTab == MainTab.habit,
              onTap: () => _selectTab(MainTab.habit),
            ),
            const SizedBox(width: 80),
            _buildNavItem(
              context: context,
              icon: Icons.calendar_month_outlined,
              selectedIcon: Icons.calendar_month_rounded,
              label: l10n.navPlan,
              isSelected: selectedTab == MainTab.plan,
              onTap: () => _selectTab(MainTab.plan),
            ),
          ],
        ),
      ),
    );
  }
}
