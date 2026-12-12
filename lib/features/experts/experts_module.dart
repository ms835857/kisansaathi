import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/language.dart';
import '../../core/routes.dart';

Future<void> initExperts() async {}

final Map<String, WidgetBuilder> expertsRoutes = {
  Routes.experts: (_) => const ExpertsScreen(),
};

class ExpertsScreen extends StatefulWidget {
  const ExpertsScreen({super.key});

  @override
  State<ExpertsScreen> createState() => _ExpertsScreenState();
}

class _ExpertsScreenState extends State<ExpertsScreen> {
  // Keep the same load when switching languages rebuilds the screen.
  late final _experts = _loadExperts();

  Future<List<Map<String, Object?>>> _loadExperts() async {
    final json = await rootBundle.loadString('assets/experts/experts.json');
    return List<Map<String, Object?>>.from(jsonDecode(json) as List<Object?>);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          return ListView(
            children: [
              ListTile(
                title: Text(tr(context, 'Sample contacts', 'نمونہ رابطے')),
              ),
              for (final expert in experts)
                ListTile(
                  title: Text(
                    tr(
                      context,
                      expert['nameEn'] as String,
                      expert['nameUr'] as String,
                    ),
                  ),
                  subtitle: Text(
                    '${tr(context, expert['specialityEn'] as String, expert['specialityUr'] as String)}\n'
                    '${tr(context, expert['cityEn'] as String, expert['cityUr'] as String)}',
                  ),
                  isThreeLine: true,
                ),
            ],
          );
        },
      ),
    );
  }
}
