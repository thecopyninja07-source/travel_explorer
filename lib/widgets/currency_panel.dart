import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/country.dart';
import '../models/currency_rate.dart';
import '../services/api_exception.dart';
import '../services/currency_service.dart';
import '../utils/format.dart';

/// Currency converter of the country, from Frankfurter: the second second API.
///
/// Frankfurter covers about 30 currencies only. When the country's currency is
/// not covered, the panel says so clearly instead of crashing.
class CurrencyPanel extends StatefulWidget {
  const CurrencyPanel({
    super.key,
    required this.country,
    this.preferredTarget,
  });

  final Country country;

  /// The currency of the student's home country, used as the default target.
  final String? preferredTarget;

  @override
  State<CurrencyPanel> createState() => _CurrencyPanelState();
}

class _CurrencyPanelState extends State<CurrencyPanel> {
  final CurrencyService _service = CurrencyService();
  final TextEditingController _amountController =
      TextEditingController(text: '100');

  List<String> _targets = const [];
  String? _target;
  CurrencyRate? _rate;
  ApiException? _error;
  bool _isLoading = false;

  String get _from => widget.country.currencyCode;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(() => setState(() {}));
    _loadSupported();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadSupported() async {
    if (_from.isEmpty) {
      setState(() {
        _error = const ApiException(
          'No currency code for this country.',
          canRetry: false,
        );
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final supported = await _service.supportedCurrencies();
      if (!mounted) return;

      if (!supported.contains(_from)) {
        setState(() {
          _isLoading = false;
          _error = ApiException(
            'Frankfurter does not support $_from. '
            'The converter covers about 30 major currencies only.',
            canRetry: false,
          );
        });
        return;
      }

      final targets = supported.where((code) => code != _from).toList()..sort();
      final preferred = widget.preferredTarget;
      final String target;
      if (preferred != null && targets.contains(preferred)) {
        target = preferred;
      } else if (targets.contains('EUR')) {
        target = 'EUR';
      } else if (targets.contains('USD')) {
        target = 'USD';
      } else {
        target = targets.first;
      }

      setState(() {
        _targets = targets;
        _target = target;
      });
      await _loadRate();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = error;
      });
    }
  }

  Future<void> _loadRate() async {
    final target = _target;
    if (target == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final rate = await _service.rate(_from, target);
      if (!mounted) return;
      setState(() {
        _rate = rate;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _rate = null;
        _isLoading = false;
        _error = error;
      });
    }
  }

  double get _amount => double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.currency_exchange,
                    size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Currency converter',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('Frankfurter',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoading && _rate == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Text('Loading exchange rate...'),
                  ],
                ),
              )
            else if (_error != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _error!.message,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  if (_error!.canRetry)
                    TextButton.icon(
                      onPressed: _loadSupported,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Retry'),
                    ),
                ],
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Amount in $_from',
                        isDense: true,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward),
                  ),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: _target,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Target',
                        isDense: true,
                      ),
                      items: _targets
                          .map((code) => DropdownMenuItem(
                                value: code,
                                child: Text(code),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _target = value);
                        _loadRate();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_rate != null) ...[
                Text(
                  '${formatMoney(_amount)} $_from = '
                  '${formatMoney(_amount * _rate!.rate)} ${_rate!.to}',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '1 $_from = ${_rate!.rate.toStringAsFixed(4)} ${_rate!.to}'
                  '${_rate!.date.isEmpty ? '' : '  -  rate of ${_rate!.date}'}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.grey.shade700),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
