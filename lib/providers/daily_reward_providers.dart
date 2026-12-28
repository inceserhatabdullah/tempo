import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tempo/models/daily_reward.dart';
import 'package:tempo/notifiers/daily_reward_notifiers.dart';
import 'package:tempo/providers/database_providers.dart';

final historicalDailyRewardSyncProvider = FutureProvider<void>((ref) async {
  await ref.read(dailyRewardNotifierProvider.notifier).syncHistoricalRewards();
});

final dailyRewardsProvider = StreamProvider<List<DailyReward>>((ref) {
  return ref.watch(dailyRewardRepositoryProvider).watchAllRewards();
});
