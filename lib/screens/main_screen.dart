import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/enums/main_tab.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/providers/main_tab.providers.dart';
import 'package:tempo/screens/home_screen.dart';
import 'package:tempo/screens/plan_screen.dart';
import 'package:tempo/screens/settings_screen.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedTab = ref.watch(selectedMainTabProvider);

    return Scaffold(
      body: IndexedStack(
        index: selectedTab.index,
        children: const [HomeScreen(), PlanScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab.index,
        onDestinationSelected: (index) => ref
            .read(selectedMainTabProvider.notifier)
            .select(MainTab.values[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.check_circle_outline),
            selectedIcon: const Icon(Icons.check_circle),
            label: l10n.navHabits,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_today_outlined),
            selectedIcon: const Icon(Icons.calendar_today),
            label: l10n.navPlan,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
