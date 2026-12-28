import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/notifiers/daily_reward_notifiers.dart';

final historicalDailyRewardSyncProvider = FutureProvider<void>((ref) async {
  await ref.read(dailyRewardNotifierProvider.notifier).syncHistoricalRewards();
});
