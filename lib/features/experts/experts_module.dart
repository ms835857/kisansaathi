import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../settings/settings_urdu_theme.dart';
import 'expert_detail_screen.dart';

Future<void> initExperts() async {}

final Map<String, WidgetBuilder> expertsRoutes = {
  Routes.experts: (context) {
    final cropId = ModalRoute.settingsOf(context)?.arguments;
    const crops = ['wheat', 'tomato', 'potato', 'corn'];
    return ExpertsScreen(
      initialCrop: crops.contains(cropId) ? cropId as String : '',
    );
  },
};

class ExpertsScreen extends StatefulWidget {
  const ExpertsScreen({super.key, this.initialCrop = ''});

  final String initialCrop;

  @override
  State<ExpertsScreen> createState() => _ExpertsScreenState();
}

class _ExpertsScreenState extends State<ExpertsScreen> {
  // Keep the same load when switching languages rebuilds the screen.
  late final _experts = _loadExperts();
  String _query = '';
  late String _crop = widget.initialCrop;

  Future<List<Map<String, Object?>>> _loadExperts() async {
    final json = await rootBundle.loadString('assets/experts/experts.json');
    return List<Map<String, Object?>>.from(jsonDecode(json) as List<Object?>);
  }

  bool _matchesFilters(Map<String, Object?> expert) {
    final crops = expert['crops'] as List;
    if (_crop.isNotEmpty && !crops.contains(_crop)) return false;

    // Match both translations so search works regardless of the app language.
    final fields = [
      expert['nameEn'] as String,
      expert['nameUr'] as String,
      expert['specialityEn'] as String,
      expert['specialityUr'] as String,
    ];
    return fields.any((text) => text.toLowerCase().contains(_query));
  }

  @override
  Widget build(BuildContext context) {
    return SettingsUrduTheme(
      child: Scaffold(
        appBar: AppBar(title: Text(tr(context, 'Experts', 'ماہرین'))),
        body: FutureBuilder(
          future: _experts,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  tr(
                    context,
                    'Could not load experts.',
                    'ماہرین کی فہرست لوڈ نہیں ہو سکی۔',
                  ),
                ),
              );
            }
            final experts = snapshot.data;
            if (experts == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final matches = experts.where(_matchesFilters).toList();
            final cropLabels = {
              '': tr(context, 'All crops', 'تمام فصلیں'),
              'wheat': tr(context, 'Wheat', 'گندم'),
              'tomato': tr(context, 'Tomato', 'ٹماٹر'),
              'potato': tr(context, 'Potato', 'آلو'),
              'corn': tr(context, 'Corn', 'مکئی'),
            };
            return FarmList(
              children: [
                FarmNotice(
                  tr(context, 'Sample contacts', 'نمونہ رابطے'),
                  warning: true,
                ),
                TextField(
                  decoration: InputDecoration(
                    labelText: tr(
                      context,
                      'Search experts',
                      'ماہرین تلاش کریں',
                    ),
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (text) =>
                      setState(() => _query = text.trim().toLowerCase()),
                ),
                Wrap(
                  spacing: 7,
                  runSpacing: 5,
                  children: [
                    for (final crop in cropLabels.entries)
                      ChoiceChip(
                        label: Text(crop.value),
                        selected: _crop == crop.key,
                        onSelected: (_) => setState(() => _crop = crop.key),
                      ),
                  ],
                ),
                if (matches.isEmpty)
                  FarmHeading(
                    tr(
                      context,
                      'No matching experts.',
                      'کوئی مماثل ماہر نہیں ملا۔',
                    ),
                  ),
                for (final expert in matches)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => ExpertDetailScreen(expert: expert),
                        ),
                      ),
                      title: Text(
                        tr(
                          context,
                          expert['nameEn'] as String,
                          expert['nameUr'] as String,
                        ),
                      ),
                      subtitle: Text(
                        "${tr(context, expert['specialityEn'] as String, expert['specialityUr'] as String)} · "
                        "${tr(context, expert['cityEn'] as String, expert['cityUr'] as String)}",
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
