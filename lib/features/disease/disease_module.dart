import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import 'disease_model.dart';
import 'disease_result.dart';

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
  final _model = DiseaseModel();
  bool _opening = false;
  bool _analyzing = false;

  Future<void> _analyze(XFile photo, String failure) async {
    setState(() => _analyzing = true);
    try {
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      await _model.load();
      if (!mounted) {
        _model.close();
        return;
      }
      final result = _model.predict(bytes);
      setState(() => _analyzing = false);
      Navigator.push<void>(
        context,
        MaterialPageRoute(builder: (_) => ScanResult(result: result)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _analyzing = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  @override
  void dispose() {
    _model.close();
    super.dispose();
  }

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
                'Use a clear photo of one tomato, potato or maize leaf in good light.',
                'اچھی روشنی میں ٹماٹر، آلو یا مکئی کے ایک پتے کی صاف تصویر لیں۔',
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
            FilledButton.icon(
              onPressed: _analyzing
                  ? null
                  : () => _analyze(
                      image,
                      tr(
                        context,
                        'Could not analyze the photo. Try a clear JPG or PNG.',
                        'تصویر کا تجزیہ نہیں ہو سکا۔ واضح JPG یا PNG آزمائیں۔',
                        listen: false,
                      ),
                    ),
              icon: const Icon(Icons.document_scanner_outlined),
              label: Text(
                _analyzing
                    ? tr(context, 'Analyzing…', 'تجزیہ ہو رہا ہے…')
                    : tr(context, 'Analyze photo', 'تصویر کا تجزیہ کریں'),
              ),
            ),
            OutlinedButton(
              onPressed: _analyzing
                  ? null
                  : () => setState(() => _image = null),
              child: Text(tr(context, 'Retake photo', 'دوبارہ تصویر لیں')),
            ),
          ],
        ],
      ),
    );
  }
}

class ScanResult extends StatelessWidget {
  const ScanResult({super.key, required this.result});
  final DiseasePrediction result;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'Scan result', 'اسکین کا نتیجہ'))),
    body: FarmList(
      children: [
        DiseaseResult(result: result),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr(context, 'Back to scan', 'اسکین پر واپس جائیں')),
        ),
      ],
    ),
  );
}
