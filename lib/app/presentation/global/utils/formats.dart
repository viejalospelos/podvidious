import 'package:podtube/app/generated/translations.g.dart';

/// `1:02:03` o `4:05`.
String formatDuration(Duration duration) {
  String two(int n) => n.toString().padLeft(2, '0');
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  final seconds = two(duration.inSeconds % 60);

  return hours > 0 ? '$hours:${two(minutes)}:$seconds' : '$minutes:$seconds';
}

/// «hace 3 días», en la unidad más grande que quepa.
String formatTimeAgo(Translations t, DateTime date, {DateTime? now}) {
  final elapsed = (now ?? DateTime.now()).difference(date);
  final days = elapsed.inDays;
  final ago = t.global.ago;

  if (days >= 365) return ago.years(n: days ~/ 365);
  if (days >= 30) return ago.months(n: days ~/ 30);
  if (days >= 7) return ago.weeks(n: days ~/ 7);
  if (days >= 1) return ago.days(n: days);
  if (elapsed.inHours >= 1) return ago.hours(n: elapsed.inHours);
  return ago.minutes(n: elapsed.inMinutes < 1 ? 1 : elapsed.inMinutes);
}
