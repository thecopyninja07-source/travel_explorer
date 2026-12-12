/// A planned trip: a country, two dates and a note.
///
/// A trip is saved with `shared_preferences` as JSON, so it survives an
/// app restart. [id] is the key used to edit or delete the trip.
class Trip {
  const Trip({
    required this.id,
    required this.countryAlpha2,
    required this.countryName,
    required this.flagUrl,
    required this.startDate,
    required this.endDate,
    required this.notes,
  });

  final String id;
  final String countryAlpha2;
  final String countryName;
  final String flagUrl;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  /// Number of days of the trip, counting both start and end day.
  int get days => endDate.difference(startDate).inDays + 1;

  /// Days left before the trip starts. Zero or less means the trip started.
  int get daysUntilStart {
    final today = DateTime.now();
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    return start.difference(DateTime(today.year, today.month, today.day)).inDays;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'countryAlpha2': countryAlpha2,
      'countryName': countryName,
      'flagUrl': flagUrl,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'notes': notes,
    };
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: (json['id'] as String?) ?? '',
      countryAlpha2: (json['countryAlpha2'] as String?) ?? '',
      countryName: (json['countryName'] as String?) ?? 'Unknown',
      flagUrl: (json['flagUrl'] as String?) ?? '',
      startDate: DateTime.tryParse((json['startDate'] as String?) ?? '') ??
          DateTime.now(),
      endDate: DateTime.tryParse((json['endDate'] as String?) ?? '') ??
          DateTime.now(),
      notes: (json['notes'] as String?) ?? '',
    );
  }
}
