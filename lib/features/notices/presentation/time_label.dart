import 'package:easy_localization/easy_localization.dart';

/// "2 h ago", "Yesterday", "Mon", "8 Dec" ... in the current language.
/// [now] is the server time from the API, not DateTime.now().
String timeLabel(DateTime published, DateTime now, String locale) {
  final numbers = NumberFormat.decimalPattern(locale);
  final diff = now.difference(published);

  if (diff.inMinutes < 1) return 'time.just_now'.tr();
  if (diff.inMinutes < 60) {
    return 'time.minutes_ago'.tr(args: [numbers.format(diff.inMinutes)]);
  }

  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(published.year, published.month, published.day);
  final days = today.difference(day).inDays;

  if (days == 0) {
    return 'time.hours_ago'.tr(args: [numbers.format(diff.inHours)]);
  }
  if (days == 1) return 'time.yesterday'.tr();
  if (days < 7) return DateFormat.E(locale).format(published);
  return DateFormat.MMMd(locale).format(published);
}
