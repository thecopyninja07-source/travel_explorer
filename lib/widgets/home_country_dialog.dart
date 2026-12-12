import 'package:flutter/material.dart';

import '../models/country.dart';
import 'flag_image.dart';

/// Opens a searchable list of countries and returns the chosen ISO code.
///
/// Used twice: to choose the home country (the personal twist), and to choose
/// the destination of a trip.
Future<String?> showCountryPicker(
  BuildContext context, {
  required List<Country> countries,
  String title = 'Choose a country',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CountryPickerSheet(countries: countries, title: title),
  );
}

class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet({required this.countries, required this.title});

  final List<Country> countries;
  final String title;

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final search = _query.trim().toLowerCase();
    final list = widget.countries
        .where((c) =>
            search.isEmpty || c.name.toLowerCase().contains(search))
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            Text(widget.title,
                style: Theme.of(context).textTheme.titleLarge),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search a country...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('No country found'))
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final country = list[index];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: SizedBox(
                              width: 40,
                              height: 26,
                              child: FlagImage(
                                url: country.flagUrl,
                                alpha2: country.alpha2,
                              ),
                            ),
                          ),
                          title: Text(country.name),
                          subtitle: Text(
                            country.capital.isEmpty
                                ? country.region
                                : '${country.capital} - ${country.region}',
                          ),
                          onTap: () => Navigator.of(context).pop(country.alpha2),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
