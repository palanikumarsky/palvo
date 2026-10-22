const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _plural(int n, String unit) => '$n $unit${n == 1 ? '' : 's'}';

/// Short relative time, e.g. "just now", "12 min ago", "1 hour ago".
String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${_plural(diff.inHours, 'hour')} ago';
  return '${_plural(diff.inDays, 'day')} ago';
}

/// Rough length of [duration] in its largest unit, e.g. "6 days",
/// "23 hours", "10 minutes". Never less than one minute.
String durationLabel(Duration duration) {
  if (duration.inDays >= 1) return _plural(duration.inDays, 'day');
  if (duration.inHours >= 1) return _plural(duration.inHours, 'hour');
  return _plural(duration.inMinutes.clamp(1, 59), 'minute');
}

/// Day and short month, e.g. "3 Oct".
String shortDate(DateTime time) {
  final local = time.toLocal();
  return '${local.day} ${_months[local.month - 1]}';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// 12-hour clock time, e.g. "8:02 AM".
String clockTime(DateTime time) {
  final local = time.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${local.hour < 12 ? 'AM' : 'PM'}';
}

/// "Today", "Yesterday", or e.g. "Mon, 6 Oct".
String dayLabel(DateTime time, {DateTime? now}) {
  final local = time.toLocal();
  now ??= DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final daysAgo = today.difference(day).inDays;
  if (daysAgo == 0) return 'Today';
  if (daysAgo == 1) return 'Yesterday';
  return '${_weekdays[local.weekday - 1]}, ${shortDate(local)}';
}

bool isSameDay(DateTime a, DateTime b) {
  final x = a.toLocal(), y = b.toLocal();
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

/// Whether [a] and [b] show the same day and the same clock time, e.g. both
/// "8:02 AM" on 3 Oct.
bool isSameMinute(DateTime a, DateTime b) {
  final x = a.toLocal(), y = b.toLocal();
  return isSameDay(x, y) && x.hour == y.hour && x.minute == y.minute;
}
