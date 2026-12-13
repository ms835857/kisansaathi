import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../../core/services.dart';

Future<void> initDisease() async {}

final Map<String, WidgetBuilder> diseaseRoutes = {
  Routes.scan: (_) => const ScanScreen(),
};

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();
  XFile? _image;
  bool _opening = false;

  Future<void> _pick(ImageSource source, String error) async {
    setState(() => _opening = true);
    try {
      final image = await _picker.pickImage(source: source, maxWidth: 1600);
      if (mounted && image != null) setState(() => _image = image);
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  void _showResult(bool uncertain) => Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => ScanResult(uncertain: uncertain)),
  );

  @override
  Widget build(BuildContext context) {
    final image = _image;
    final error = tr(
      context,
      'Could not open the image picker.',
      'تصویر منتخب نہیں ہو سکی۔',
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          image == null
              ? tr(context, 'Scan a leaf', 'پتے کا اسکین')
              : tr(context, 'Review photo', 'تصویر دیکھیں'),
        ),
      ),
      bottomNavigationBar: image == null ? const FarmNavigation(2) : null,
      body: FarmList(
        children: [
          if (image == null) ...[
            FarmHeading(
              tr(context, 'Check a leaf', 'پتے کا معائنہ'),
              detail: tr(
                context,
                'Use a clear photo of one leaf in good light.',
                'اچھی روشنی میں ایک پتے کی صاف تصویر لیں۔',
              ),
            ),
            Container(
              height: 216,
              decoration: BoxDecoration(
                color: forest,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  border: Border.all(color: lime),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: const Icon(Icons.eco, color: leaf, size: 66),
              ),
            ),
            FilledButton.icon(
              onPressed: _opening
                  ? null
                  : () => _pick(ImageSource.camera, error),
              icon: const Icon(Icons.photo_camera),
              label: Text(tr(context, 'Take photo', 'تصویر لیں')),
            ),
            OutlinedButton.icon(
              onPressed: _opening
                  ? null
                  : () => _pick(ImageSource.gallery, error),
              icon: const Icon(Icons.photo_library),
              label: Text(
                tr(context, 'Choose from gallery', 'گیلری سے منتخب کریں'),
              ),
            ),
          ] else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                File(image.path),
                height: 260,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => FarmNotice(error, warning: true),
              ),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _image = null),
              child: Text(tr(context, 'Retake photo', 'دوبارہ تصویر لیں')),
            ),
          ],
          FarmNotice(
            tr(context, 'Demo scan', 'نمونہ اسکین'),
            detail: tr(
              context,
              'The model is unavailable. Sample results are unrelated to your photo.',
              'ماڈل دستیاب نہیں۔ نمونہ نتائج آپ کی تصویر پر مبنی نہیں ہیں۔',
            ),
            warning: true,
          ),
          FilledButton.tonal(
            onPressed: () => _showResult(false),
            child: Text(
              tr(context, 'View sample result', 'نمونہ نتیجہ دیکھیں'),
            ),
          ),
          OutlinedButton(
            onPressed: () => _showResult(true),
            child: Text(
              tr(context, 'View uncertain result', 'غیر یقینی نتیجہ دیکھیں'),
            ),
          ),
        ],
      ),
    );
  }
}

class ScanResult extends StatelessWidget {
  const ScanResult({super.key, required this.uncertain});
  final bool uncertain;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'Scan result', 'اسکین کا نتیجہ'))),
    body: FarmList(
      children: [
        const SampleNotice(),
        if (uncertain)
          FarmNotice(
            tr(context, 'Not sure about this leaf', 'پتے کی شناخت یقینی نہیں'),
            detail: tr(
              context,
              'Retake the photo in good light, or ask an expert.',
              'اچھی روشنی میں دوبارہ تصویر لیں یا ماہر سے پوچھیں۔',
            ),
            warning: true,
          )
        else ...[
          FarmHeading(
            tr(context, 'Tomato early blight', 'ٹماٹر کا ارلی بلائٹ'),
            detail: tr(
              context,
              'Example match · 87% confidence',
              'نمونہ مماثلت · ۸۷٪ اعتماد',
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.eco),
              title: Text(tr(context, 'Likely cause', 'ممکنہ وجہ')),
              subtitle: Text(
                tr(context, 'Fungal leaf disease', 'پتے کی پھپھوندی کی بیماری'),
              ),
            ),
          ),
          FarmNotice(
            tr(context, 'Before spraying', 'اسپرے کرنے سے پہلے'),
            detail: tr(
              context,
              'Verify the result with an expert.',
              'ماہر سے نتیجے کی تصدیق کرائیں۔',
            ),
            warning: true,
          ),
        ],
        FilledButton(
          onPressed: () => Services.shop.openExperts(
            context,
            cropId: uncertain ? null : 'tomato',
          ),
          child: Text(tr(context, 'Ask an expert', 'ماہر سے پوچھیں')),
        ),
        if (!uncertain)
          OutlinedButton(
            onPressed: () => Services.shop.openStore(context),
            child: Text(tr(context, 'Browse farm store', 'زرعی دکان دیکھیں')),
          ),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr(context, 'Back to scan', 'اسکین پر واپس جائیں')),
        ),
      ],
    ),
  );
}
