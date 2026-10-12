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
String shortDate(DateTime time) => '${time.day} ${_months[time.month - 1]}';
