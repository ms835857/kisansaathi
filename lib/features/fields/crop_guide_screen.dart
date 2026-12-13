import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/farm_ui.dart';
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
            return Center(
              child: Text(
                tr(
                  context,
                  'Could not load crop guide.',
                  'فصل کی رہنمائی لوڈ نہیں ہو سکی۔',
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final crops = snapshot.data!;
          if (cropId == null) {
            return FarmList(
              children: [
                for (final crop in crops)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.local_florist),
                      title: Text(_text(context, crop['name'])),
                      subtitle: Text(_text(context, crop['season'])),
                      onTap: () => Navigator.pushNamed(
                        context,
                        Routes.cropGuide,
                        arguments: crop['id'] as String,
                      ),
                    ),
                  ),
              ],
            );
          }
          final matches = crops.where((crop) => crop['id'] == cropId);
          if (matches.isEmpty) {
            return Center(
              child: Text(tr(context, 'Crop not found.', 'فصل نہیں ملی۔')),
            );
          }
          final crop = matches.first;
          return FarmList(
            children: [
              FarmNotice(
                _text(context, crop['name']),
                detail: tr(context, 'Crop profile', 'فصل کی معلومات'),
              ),
              const SizedBox(height: 8),
              Text(
                tr(
                  context,
                  'General Punjab guidance; check local conditions.',
                  'پنجاب کی عمومی رہنمائی؛ مقامی حالات بھی دیکھیں۔',
                ),
              ),
              const SizedBox(height: 12),
              _section(
                context,
                'Season',
                'موسم',
                _text(context, crop['season']),
              ),
              _section(
                context,
                'Sowing time',
                'بوائی کا وقت',
                _text(context, crop['sowingTime']),
              ),
              _section(
                context,
                'Care',
                'دیکھ بھال',
                _text(context, crop['care']),
              ),
              Text(tr(context, 'Common diseases', 'عام بیماریاں')),
              for (final disease in crop['diseases'] as List<dynamic>)
                ListTile(title: Text(_text(context, disease))),
              if ((crop['tasks'] as List<dynamic>).isNotEmpty)
                Text(tr(context, 'Care tasks', 'دیکھ بھال کے کام')),
              for (final task in crop['tasks'] as List<dynamic>)
                ListTile(title: Text(_text(context, task))),
              FilledButton(
                onPressed: () => Navigator.pushNamed(context, Routes.schedule),
                child: Text(tr(context, 'Open schedule', 'شیڈول کھولیں')),
              ),
              TextButton(
                onPressed: () => launchUrl(
                  Uri.parse(crop['source'] as String),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(
                  tr(
                    context,
                    'Punjab Agriculture Department',
                    'محکمہ زراعت پنجاب',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _section(BuildContext context, String en, String ur, String value) {
    return Card(
      child: ListTile(title: Text(tr(context, en, ur)), subtitle: Text(value)),
    );
  }
}
