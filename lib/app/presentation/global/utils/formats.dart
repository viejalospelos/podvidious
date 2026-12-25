import 'package:intl/intl.dart';
import 'package:podvidious/app/generated/translations.g.dart';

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

/// `523`, `7K`, `2,1M`. Con un decimal solo por debajo de 10, y sin redondear
/// hacia arriba, como YouTube.
String formatCount(int count, String languageCode) {
  if (count < 1000) return '$count';

  final (unit, suffix) = count < 1000000 ? (1000, 'K') : (1000000, 'M');
  final value = count < 10 * unit
      ? (count * 10 ~/ unit) / 10
      : (count ~/ unit).toDouble();
  return '${NumberFormat('0.#', languageCode).format(value)}$suffix';
}
