import 'package:flutter/material.dart';

import '../../core/language.dart';
import '../../core/services.dart';
import 'disease_config.dart';
import 'disease_model.dart';

class DiseaseResult extends StatelessWidget {
  final DiseasePrediction result;

  const DiseaseResult({super.key, required this.result});

  String _translated(BuildContext context, dynamic value) {
    final text = value as Map<String, dynamic>;
    return tr(context, text['en'] as String, text['ur'] as String);
  }

  @override
  Widget build(BuildContext context) {
    final info = result.info;
    final unsure = result.confidence < diseaseConfidenceThreshold;
    final healthy = info['healthy'] == true;
    final crop = info['crop'] as String;
    final medicine = info['medicine'] as String? ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          unsure
              ? tr(context, 'Uncertain result', 'غیر یقینی نتیجہ')
              : _translated(context, info['name']),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(
          '${tr(context, 'Confidence', 'اعتماد')}: '
          '${(result.confidence * 100).toStringAsFixed(1)}%',
        ),
        if (unsure) ...[
          const SizedBox(height: 8),
          Text(
            tr(
              context,
              'Not sure, retake photo or ask an expert.',
              'یقین نہیں، دوبارہ تصویر لیں یا ماہر سے پوچھیں۔',
            ),
          ),
        ] else ...[
          const SizedBox(height: 8),
          Text(
            tr(context, 'Cause', 'وجہ'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(_translated(context, info['cause'])),
          const SizedBox(height: 8),
          Text(
            tr(context, 'What to do', 'کیا کریں'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(_translated(context, info['treatment'])),
        ],
        const SizedBox(height: 8),
        if (!healthy)
          Text(
            tr(
              context,
              'Verify with an expert before spraying. Follow the local product label.',
              'سپرے سے پہلے ماہر سے تصدیق کریں۔ مقامی دوا کے لیبل پر عمل کریں۔',
            ),
          ),
        if (!unsure && !healthy && medicine.isNotEmpty) ...[
          OutlinedButton(
            onPressed: () => Services.shop.openStore(context, query: medicine),
            child: Text(tr(context, 'Search shop', 'دکان میں تلاش کریں')),
          ),
        ],
        OutlinedButton(
          onPressed: () =>
              Services.shop.openExperts(context, cropId: unsure ? null : crop),
          child: Text(tr(context, 'Ask an expert', 'ماہر سے پوچھیں')),
        ),
      ],
    );
  }
}
