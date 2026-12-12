import 'package:flutter/material.dart';

import '../../core/language.dart';
import 'mandi_chart.dart';
import 'mandi_config.dart';
import 'mandi_data.dart';

class MandiScreen extends StatefulWidget {
  const MandiScreen({super.key});

  @override
  State<MandiScreen> createState() => _MandiScreenState();
}

class _MandiScreenState extends State<MandiScreen> {
  List<MandiRate> _allRates = [];
  String _selectedCrop = mandiCrops.keys.first;
  String _selectedCity = mandiCities.keys.first;
  int _selectedDays = 7;
  bool _isLoading = true;
  bool _didReadArgs = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didReadArgs) return;
    _didReadArgs = true;
    // Voice feature can open /mandi with an optional cropId string argument.
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String && mandiCrops.containsKey(arg.toLowerCase())) {
      _selectedCrop = arg.toLowerCase();
    }
  }

  Future<void> _load() async {
    final rates = await loadMandiRates();
    if (!mounted) return;
    setState(() {
      _allRates = rates;
      _isLoading = false;
    });
  }

  Widget _trendWidget(BuildContext context, List<MandiRate> visible) {
    if (visible.length < 2) return const SizedBox.shrink();
    final latest = visible.last.price;
    final previous = visible[visible.length - 2].price;
    final diff = latest - previous;

    final IconData icon;
    final Color color;
    if (diff > 0) {
      icon = Icons.arrow_upward;
      color = Colors.green;
    } else if (diff < 0) {
      icon = Icons.arrow_downward;
      color = Colors.red;
    } else {
      icon = Icons.remove;
      color = Colors.grey;
    }

    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 4),
        Text(
          '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(0)} '
          '${tr(context, 'vs previous day', 'گزشتہ دن کے مقابلے میں')}',
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = filterMandiRates(
      _allRates,
      _selectedCrop,
      _selectedCity,
      _selectedDays,
    );
    final latest = visible.isEmpty ? null : visible.last;

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Mandi rates', 'منڈی کے نرخ'))),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: Colors.amber.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      tr(
                        context,
                        'Sample data, not live rates',
                        'نمونہ ڈیٹا، براہِ راست نرخ نہیں',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCrop,
                        decoration: InputDecoration(
                          labelText: tr(context, 'Crop', 'فصل'),
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          for (final entry in mandiCrops.entries)
                            DropdownMenuItem(
                              value: entry.key,
                              child: Text(tr(context, entry.value.$1, entry.value.$2)),
                            ),
                        ],
                        onChanged: (v) => setState(() => _selectedCrop = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCity,
                        decoration: InputDecoration(
                          labelText: tr(context, 'City', 'شہر'),
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          for (final entry in mandiCities.entries)
                            DropdownMenuItem(
                              value: entry.key,
                              child: Text(tr(context, entry.value.$1, entry.value.$2)),
                            ),
                        ],
                        onChanged: (v) => setState(() => _selectedCity = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (latest != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PKR ${latest.price.toStringAsFixed(0)}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(tr(context, mandiUnitEn, mandiUnitUr)),
                          const SizedBox(height: 8),
                          _trendWidget(context, visible),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final days in [7, 30]) ...[
                      ChoiceChip(
                        label: Text(
                          tr(context, '$days days', '$days دن'),
                        ),
                        selected: _selectedDays == days,
                        onSelected: (_) => setState(() => _selectedDays = days),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                MandiPriceChart(rates: visible),
              ],
            ),
    );
  }
}
