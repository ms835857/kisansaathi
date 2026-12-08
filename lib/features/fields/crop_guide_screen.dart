import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/language.dart';
import '../../core/routes.dart';

class CropGuideScreen extends StatefulWidget {
  const CropGuideScreen({super.key});

  @override
  State<CropGuideScreen> createState() => _CropGuideScreenState();
}

class _CropGuideScreenState extends State<CropGuideScreen> {
  late final Future<List<dynamic>> _crops = _loadCrops();

  Future<List<dynamic>> _loadCrops() async {
    final json = await rootBundle.loadString('assets/schedule/crops.json');
    return jsonDecode(json) as List<dynamic>;
  }

  String _text(BuildContext context, dynamic value) =>
      tr(context, value['en'] as String, value['ur'] as String);

  @override
  Widget build(BuildContext context) {
    final cropId = ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Crop guide', 'فصل کی رہنمائی'))),
      body: FutureBuilder<List<dynamic>>(
        future: _crops,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(tr(context,
                'Could not load crop guide.', 'فصل کی رہنمائی لوڈ نہیں ہو سکی۔')));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final crops = snapshot.data!;
          if (cropId == null) {
            return ListView(children: [
              for (final crop in crops)
                ListTile(
                  title: Text(_text(context, crop['name'])),
                  subtitle: Text(_text(context, crop['season'])),
                  onTap: () => Navigator.pushNamed(context, Routes.cropGuide,
                      arguments: crop['id'] as String),
                ),
            ]);
          }
          final matches = crops.where((crop) => crop['id'] == cropId);
          if (matches.isEmpty) {
            return Center(child: Text(tr(context,
                'Crop not found.', 'فصل نہیں ملی۔')));
          }
          final crop = matches.first;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(_text(context, crop['name']),
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(tr(context,
                'General Punjab guidance; check local conditions.',
                'پنجاب کی عمومی رہنمائی؛ مقامی حالات بھی دیکھیں۔')),
              const SizedBox(height: 12),
              _section(context, 'Season', 'موسم', _text(context, crop['season'])),
              _section(context, 'Sowing time', 'بوائی کا وقت',
                  _text(context, crop['sowingTime'])),
              _section(context, 'Care', 'دیکھ بھال',
                  _text(context, crop['care'])),
              Text(tr(context, 'Common diseases', 'عام بیماریاں')),
              for (final disease in crop['diseases'] as List<dynamic>)
                ListTile(title: Text(_text(context, disease))),
              Text(tr(context, 'Care tasks', 'دیکھ بھال کے کام')),
              for (final task in crop['tasks'] as List<dynamic>)
                ListTile(title: Text(_text(context, task))),
              const SizedBox(height: 8),
              Text(tr(context,
                'Source: Punjab Agriculture Department',
                'ماخذ: محکمہ زراعت پنجاب')),
            ],
          );
        },
      ),
    );
  }

  Widget _section(BuildContext context, String en, String ur, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr(context, en, ur),
              style: Theme.of(context).textTheme.titleMedium),
          Text(value),
        ],
      ),
    );
  }
}
