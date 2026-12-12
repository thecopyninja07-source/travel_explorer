/// Ready-to-show text helpers. They keep the widgets free of formatting code.
String formatNumber(num value) {
  final text = value.round().abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < text.length; i++) {
    if (i > 0 && (text.length - i) % 3 == 0) buffer.write(',');
    buffer.write(text[i]);
  }
  return buffer.toString();
}

String formatKm(double km) {
  if (km < 10) return '${km.toStringAsFixed(1)} km';
  return '${formatNumber(km)} km';
}

String formatMoney(double value) {
  if (value > 1000) return formatNumber(value);
  return value.toStringAsFixed(2);
}

String formatDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}

/// "in 12 days", "today", "started 3 days ago".
String formatCountdown(int days) {
  if (days > 1) return 'in $days days';
  if (days == 1) return 'tomorrow';
  if (days == 0) return 'today';
  if (days == -1) return 'started yesterday';
  return 'started ${-days} days ago';
}
