import 'package:material_ui/material_ui.dart';
import 'package:tempo/screens/daily_reward_screen.dart';

Future<void> showDailyRewardsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const DailyRewardsScreen(),
  );
}
