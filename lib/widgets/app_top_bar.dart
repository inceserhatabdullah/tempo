import 'package:material_ui/material_ui.dart';
import 'package:tempo/l10n/app_localizations.dart';
import 'package:tempo/screens/daily_reward_screen.dart';
import 'package:tempo/screens/settings_screen.dart';
import 'package:tempo/widgets/notification_bell_button.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _openSettings(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: colors.scrim.withValues(alpha: 0.48),
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 28,
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.none,
          child: SizedBox(
            width: double.maxFinite,
            height: MediaQuery.sizeOf(dialogContext).height * 0.86,
            child: const SettingsScreen(),
          ),
        );
      },
    );
  }

  void _openDailyRewards(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const DailyRewardsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      actions: [
        IconButton(
          tooltip: l10n.navSettings,
          style: IconButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            fixedSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: () => _openSettings(context),
          icon: const Icon(Icons.settings_rounded, size: 24),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: l10n.dailyRewardsTitle,
          style: IconButton.styleFrom(
            backgroundColor: colors.tertiaryContainer,
            foregroundColor: colors.onTertiaryContainer,
            fixedSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: () => _openDailyRewards(context),
          icon: const Icon(Icons.star_rounded, size: 24),
        ),
        const SizedBox(width: 8),
        const NotificationBellButton(),
        const SizedBox(width: 8),
      ],
    );
  }
}
