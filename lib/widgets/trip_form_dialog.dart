import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../utils/format.dart';
import 'home_country_dialog.dart';

/// Opens the trip form. Returns the new or edited [Trip], or null on cancel.
Future<Trip?> showTripForm(
  BuildContext context, {
  required List<Country> countries,
  Trip? existing,
}) {
  return showDialog<Trip>(
    context: context,
    builder: (_) => _TripFormDialog(countries: countries, existing: existing),
  );
}

/// Form with the three trip fields: destination, dates and notes.
class _TripFormDialog extends StatefulWidget {
  const _TripFormDialog({required this.countries, this.existing});

  final List<Country> countries;
  final Trip? existing;

  @override
  State<_TripFormDialog> createState() => _TripFormDialogState();
}

class _TripFormDialogState extends State<_TripFormDialog> {
  final _notesController = TextEditingController();

  Country? _destination;
  DateTimeRange? _dates;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      for (final country in widget.countries) {
        if (country.alpha2 == existing.countryAlpha2) _destination = country;
      }
      _dates = DateTimeRange(start: existing.startDate, end: existing.endDate);
      _notesController.text = existing.notes;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDestination() async {
    final alpha2 = await showCountryPicker(
      context,
      countries: widget.countries,
      title: 'Trip destination',
    );
    if (alpha2 == null) return;
    for (final country in widget.countries) {
      if (country.alpha2 == alpha2) {
        setState(() => _destination = country);
        return;
      }
    }
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDateRange: _dates,
      helpText: 'Trip dates',
    );
    if (picked == null) return;
    setState(() => _dates = picked);
  }

  void _save() {
    final destination = _destination;
    final dates = _dates;
    if (destination == null || dates == null) return;

    final trip = Trip(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      countryAlpha2: destination.alpha2,
      countryName: destination.name,
      flagUrl: destination.flagUrl,
      startDate: dates.start,
      endDate: dates.end,
      notes: _notesController.text.trim(),
    );
    Navigator.of(context).pop(trip);
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _destination != null && _dates != null;

    return AlertDialog(
      title: Text(_isEditing ? 'Edit trip' : 'New trip'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.flag_outlined),
              title: Text(_destination?.name ?? 'Choose a destination'),
              subtitle: Text(
                _destination == null
                    ? 'Tap to pick a country'
                    : _destination!.capital.isEmpty
                        ? _destination!.region
                        : _destination!.capital,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDestination,
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.date_range),
              title: Text(
                _dates == null
                    ? 'Choose dates'
                    : '${formatDate(_dates!.start)} - ${formatDate(_dates!.end)}',
              ),
              subtitle: Text(
                _dates == null
                    ? 'Tap to open the calendar'
                    : '${_dates!.duration.inDays + 1} days',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDates,
            ),
            const Divider(),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Hotel, places to visit...',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: canSave ? _save : null,
          child: Text(_isEditing ? 'Save' : 'Add trip'),
        ),
      ],
    );
  }
}
