// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get homeEmptyMessage => 'Bugün için alışkanlık yok';

  @override
  String get moreHabits => 'Daha fazla alışkanlık';

  @override
  String get addHabitTitle => 'Yeni alışkanlık';

  @override
  String get addPlanTitle => 'Yeni plan';

  @override
  String get habitNameLabel => 'Alışkanlık adı';

  @override
  String get saveButton => 'Kaydet';

  @override
  String get templateReadBook => 'Kitap oku';

  @override
  String get templateDrinkWater => 'Su iç';

  @override
  String get templateExercise => 'Egzersiz yap';

  @override
  String get templateWalk => 'Yürüyüş yap';

  @override
  String get templateMeditate => 'Meditasyon yap';

  @override
  String get templateSleepEarly => 'Erken uyu';

  @override
  String get templateforeignLanguage => 'Dil çalış';

  @override
  String get templateJournal => 'Günlük yaz';

  @override
  String get templateWakeUpEarly => 'Erken kalk';

  @override
  String get templateLimitScreenTime => 'Ekran süresini sınırla';

  @override
  String get templateBalancedNutrition => 'Dengeli beslen';

  @override
  String get reminderTimeLabel => 'Son tamamlama saati';

  @override
  String get planDurationCustom => 'Özel';

  @override
  String get planReminderCustom => 'Özel';

  @override
  String get planWeeklyView => 'Haftalık';

  @override
  String get planMonthlyView => 'Aylık';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String durationHoursOnly(int hours) {
    return '$hours sa';
  }

  @override
  String durationMinutesOnly(int minutes) {
    return '$minutes dk';
  }

  @override
  String get durationApply => 'Uygula';

  @override
  String durationBefore(String duration) {
    return '$duration önce';
  }

  @override
  String get planAllDay => 'Tüm gün';

  @override
  String get planAdd => 'Plan ekle';

  @override
  String get planTitleLabel => 'Başlık';

  @override
  String get planNoteLabel => 'Not (isteğe bağlı)';

  @override
  String get planPickTime => 'Saat seç';

  @override
  String get planDurationLabel => 'Süre';

  @override
  String get planReminderLabel => 'Hatırlatma';

  @override
  String get planReminderOff => 'Kapalı';

  @override
  String get planReminderAtStart => 'Başlangıçta';

  @override
  String planMinutesBefore(int minutes) {
    return '$minutes dk önce';
  }

  @override
  String planMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get planSave => 'Kaydet';

  @override
  String get navHabits => 'Alışkanlıklar';

  @override
  String get navPlan => 'Plan';

  @override
  String get planEdit => 'Planı düzenle';

  @override
  String get planDelete => 'Sil';

  @override
  String get planDeleted => 'Plan silindi';

  @override
  String get habitDeleted => 'Alışkanlık silindi';

  @override
  String get habitUndo => 'Geri al';

  @override
  String get planUndo => 'Geri al';

  @override
  String get planClearTime => 'Saati kaldır';

  @override
  String get errorGeneric => 'Bir şeyler ters gitti';

  @override
  String get planMarkDone => 'Tamamlandı olarak işaretle';

  @override
  String get planMarkUndone => 'Tamamlanmadı olarak işaretle';

  @override
  String get habitDelete => 'Sil';

  @override
  String get habitCompleted => 'Alışkanlık tamamlandı';

  @override
  String get habitNotCompleted => 'Alışkanlık tamamlanmadı';

  @override
  String get habitDeleteConfirmTitle => 'Bu alışkanlık silinsin mi?';

  @override
  String get habitDeleteConfirmMessage =>
      'Listenden kaldırılır. Geçmiş ilerlemen korunur.';

  @override
  String get planDeleteConfirmMessage =>
      'Bu planı silmek istediğinizden emin misiniz? Bu işlem geri alınabilir.';

  @override
  String get cancelButton => 'Vazgeç';

  @override
  String get editHabitTitle => 'Alışkanlığı düzenle';

  @override
  String get previousDayTooltip => 'Önceki gün';

  @override
  String get nextDayTooltip => 'Sonraki gün';

  @override
  String get pastDayEmptyMessage => 'Bu günde alışkanlık yok';

  @override
  String get planEmptyMessage => 'Bu günde plan yok';

  @override
  String get dailyRewardsAchievementStarting => 'Yolculuğun başlıyor';

  @override
  String get dailyRewardsAchievementStartingDescription =>
      'İlk başarını kazanmak için habitlerini tamamla.';

  @override
  String dailyRewardsAchievementUnlocked(int days) {
    return '$days tam tamamlanan gün ile kazanıldı';
  }

  @override
  String get dailyRewardsAchievementHint =>
      'Bir başarı kazanmak için o gün planladığın tüm alışkanlıkları tamamla. Tamamladığın gün sayısı arttıkça yeni başarımlar açılır.';

  @override
  String get dailyRewardsAchievementFirstStep => 'İlk Adım';

  @override
  String get dailyRewardsAchievementConsistency => 'İstikrar';

  @override
  String get dailyRewardsAchievementDedicated => 'Kararlılık';

  @override
  String get dailyRewardsAchievementUnstoppable => 'Durdurulamaz';

  @override
  String get dailyRewardsAchievementCentury => 'Yüzler Kulübü';

  @override
  String get dailyRewardsAllAchievementsUnlocked => 'Tüm başarılar kazanıldı!';

  @override
  String get dailyRewardsOverallPerformance => 'Genel performans';

  @override
  String get dailyRewardsCompletedHabits => 'Tamamlanan habit';

  @override
  String get dailyRewardsSuccessRate => 'Başarı oranı';

  @override
  String get dailyRewardsCurrentStreak => 'Mevcut seri';

  @override
  String get dailyRewardsFullyCompletedDays => 'Tamamlanan gün';

  @override
  String get dailyRewardsMonthlyHistory => 'Aylık geçmiş';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get languageLabel => 'Dil';

  @override
  String get themeLabel => 'Tema';

  @override
  String get systemOption => 'Sistem';

  @override
  String get lightThemeOption => 'Açık';

  @override
  String get darkThemeOption => 'Koyu';

  @override
  String get turkishLanguageName => 'Türkçe';

  @override
  String get englishLanguageName => 'İngilizce';

  @override
  String get notificationsLabel => 'Bildirimler';

  @override
  String get notificationsDescription => 'Alışkanlık ve plan hatırlatmaları';

  @override
  String get notificationsPermissionDenied =>
      'Bildirim izni verilmedi. Cihaz ayarlarından izin verebilirsin.';

  @override
  String get habitReminderChannelName => 'Alışkanlık hatırlatmaları';

  @override
  String get habitReminderTitle => 'Alışkanlık hatırlatması';

  @override
  String habitReminderBody(int count) {
    return '$count alışkanlık seni bekliyor';
  }

  @override
  String get planReminderChannelName => 'Plan hatırlatmaları';

  @override
  String get planReminderBody => 'Planın yaklaşıyor';

  @override
  String get notificationsScreenTitle => 'Bildirimler';

  @override
  String get notificationsEmpty => 'Henüz bildirim yok';

  @override
  String get markAllAsRead => 'Tümünü okundu işaretle';

  @override
  String get notificationsTooltip => 'Bildirimler';

  @override
  String notificationHabitText(String title) {
    return 'Unutma: $title';
  }

  @override
  String notificationPlanText(String title) {
    return 'Yaklaşıyor: $title';
  }

  @override
  String get notificationSourceMissing => 'Bu öğe artık yok';

  @override
  String get notificationFilterAll => 'Tümü';

  @override
  String get notificationFilterUnread => 'Okunmamış';

  @override
  String get notificationToday => 'Bugün';

  @override
  String get notificationYesterday => 'Dün';

  @override
  String get notificationEarlier => 'Daha önce';

  @override
  String get notificationDelete => 'Sil';

  @override
  String get notificationUndo => 'Geri al';

  @override
  String get notificationDeleted => 'Bildirim silindi';

  @override
  String get notificationAllDeleted => 'Tüm bildirimler silindi';

  @override
  String get notificationMarkedAllAsRead =>
      'Tüm bildirimler okundu olarak işaretlendi';

  @override
  String get notificationAllDeleteTitle => 'Tüm bildirimleri sil';

  @override
  String get notificationAllDeleteMessage =>
      'Tüm bildirimleri silmek istediğinizden emin misiniz?';

  @override
  String get notificationDeleteAll => 'Tümünü sil';

  @override
  String notificationAllCount(int count) {
    return '$count bildirim';
  }

  @override
  String get notificationRetentionInfo => 'Bildirimler 3 gün saklanır';

  @override
  String get dashboardCurrentStreak => 'Mevcut seri';

  @override
  String get dashboardLongestStreak => 'En uzun seri';

  @override
  String dashboardDays(int count) {
    return '$count gün';
  }

  @override
  String get dashboardCompletedDays => 'Tamamlanan gün';

  @override
  String get dashboardCompletionRate => 'Tamamlama oranı';

  @override
  String get dashboardProgress => 'İlerlemen';

  @override
  String dashboardNextMilestone(int count) {
    return '$count günlük hedef';
  }

  @override
  String get dashboardWeeklyFrequency => 'Haftalık sıklık';

  @override
  String get dashboardThisWeek => 'Haftalık';

  @override
  String get dashboardThisYear => 'Yıllık';

  @override
  String get dashboardThisMonthly => 'Aylık';

  @override
  String get dashboardStreakHistory => 'Seri geçmişi';

  @override
  String get dashboardNoData => 'Henüz ilerleme verisi yok';

  @override
  String get dailyRewardsTitle => 'Günlük İlerleme';

  @override
  String get dailyRewardsToday => 'Bugünkü İlerleme';

  @override
  String get dailyRewardsHistory => 'İlerleme Geçmişi';

  @override
  String get dailyRewardsNoPlan => 'Bugün planlanmış alışkanlık yok';

  @override
  String get dailyRewardsNoPlanDescription =>
      'Bugün tamamlaman gereken bir alışkanlık bulunmuyor.';

  @override
  String dailyRewardsCompletion(int completed, int planned) {
    return '$completed / $planned alışkanlık tamamlandı';
  }

  @override
  String get dailyRewardsEmptyHistory => 'Henüz ilerleme geçmişin bulunmuyor.';

  @override
  String get dailyRewardsLoadError => 'İlerleme yüklenirken bir hata oluştu.';

  @override
  String get dailyRewardsWeeklyOverview => 'Son 7 Günün İlerlemesi';

  @override
  String get dailyRewardsMonthlySummary => 'Bu ayki ilerlemen';

  @override
  String dailyRewardsCompletedDays(int count) {
    return '$count başarılı gün';
  }

  @override
  String dailyRewardsProgressDays(int count) {
    return '$count ilerleme kaydedilen gün';
  }

  @override
  String get dailyProgressComplete => 'Günlük hedef tamamlandı!';

  @override
  String get dailyProgressNotStarted => 'Henüz başlanmadı';

  @override
  String get dailyProgressInProgress => 'İyi ilerleme';

  @override
  String get dailyRewardCelebrationButton => 'Tamam';

  @override
  String get dailyRewardCelebrationTitle => 'Tüm alışkanlıklar tamamlandı!';

  @override
  String get dailyRewardCelebrationMessage =>
      'Bugünkü bütün alışkanlıklarını tamamladın. Harika iş!';

  @override
  String get homeGreetingMorning => 'Günaydın,';

  @override
  String get homeGreetingAfternoon => 'İyi günler,';

  @override
  String get homeGreetingEvening => 'İyi akşamlar,';

  @override
  String get homeHeadline => 'Tempo\'yu yakala!';

  @override
  String get homeDailyGoalLabel => 'GÜNLÜK HEDEF';

  @override
  String get homeDayStreak => 'Günlük seri';

  @override
  String get homeThisWeek => 'Haftalık';

  @override
  String get homeTotalBadges => 'Toplam rozet';

  @override
  String get homeEditOrder => 'Sırayı düzenle';

  @override
  String get homeMotivationTitle => 'Her gün küçük adımlar';

  @override
  String get homeMotivationDescription => 'Büyük değişimlere dönüşür.';

  @override
  String get dailyProgressNotStartedMessage =>
      'Küçük adımlar önemlidir. Bir alışkanlık seç ve başlamaya koyul!';

  @override
  String get dailyProgressInProgressMessage =>
      'Güzel ilerliyorsun. Devam et ve hedeflerini tamamla!';

  @override
  String get notificationMarkAsRead => 'Okundu olarak işaretle';

  @override
  String get notificationMarkAsUnread => 'Okunmadı olarak işaretle';
}
