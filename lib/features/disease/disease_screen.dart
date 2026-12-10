import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/language.dart';
import 'disease_model.dart';
import 'disease_result.dart';

class DiseaseScreen extends StatefulWidget {
  const DiseaseScreen({super.key});

  @override
  State<DiseaseScreen> createState() => _DiseaseScreenState();
}

class _DiseaseScreenState extends State<DiseaseScreen> {
  final _model = DiseaseModel();
  final _picker = ImagePicker();
  Uint8List? _photo;
  DiseasePrediction? _result;
  bool _busy = false;
  String? _error;

  Future<void> _scan(ImageSource source, String errorText) async {
    try {
      // A cancelled picker is not an error and should preserve the last result.
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return;
      if (!mounted) return;
      setState(() { _busy = true; _error = null; _result = null; });
      final bytes = await picked.readAsBytes();
      await _model.load();
      final result = _model.predict(bytes);
      if (!mounted) return;
      setState(() { _photo = bytes; _result = result; });
    } catch (error) {
      debugPrint('Disease scan failed: $error');
      if (mounted) setState(() => _error = errorText);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _model.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errorText = tr(context,
        'Could not scan this photo. Try another JPG or PNG.',
        'اس تصویر کی جانچ نہیں ہو سکی۔ دوسری JPG یا PNG آزمائیں۔');
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Disease scan', 'بیماری کی جانچ'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(tr(context,
            'Take a clear, close photo of one tomato, potato or corn leaf.',
            'ٹماٹر، آلو یا مکئی کے ایک پتے کی واضح اور قریب سے تصویر لیں۔')),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _busy ? null : () => _scan(ImageSource.camera, errorText),
          icon: const Icon(Icons.camera_alt),
          label: Text(tr(context, 'Take photo', 'تصویر لیں')),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _scan(ImageSource.gallery, errorText),
          icon: const Icon(Icons.photo_library),
          label: Text(tr(context, 'Choose photo', 'تصویر منتخب کریں')),
        ),
        if (_busy) const Center(child: CircularProgressIndicator()),
        if (_error != null) Text(_error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error)),
        if (_photo != null) ...[
          const SizedBox(height: 12),
          Image.memory(_photo!, height: 220, fit: BoxFit.contain),
        ],
        if (_result != null) DiseaseResult(result: _result!),
        const SizedBox(height: 16),
        Text(tr(context,
            'Model trained on PlantVillage photos with plain backgrounds. '
            'Field photos may be less accurate. Wheat is not supported.',
            'ماڈل سادہ پس منظر والی PlantVillage تصاویر سے سیکھا ہے۔ '
            'کھیت کی تصاویر میں درستگی کم ہو سکتی ہے۔ گندم شامل نہیں۔')),
      ]),
    );
  }
}
