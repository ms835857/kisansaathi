import 'package:flutter/material.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';
import 'field_store.dart';
import '../schedule/task_store.dart';

class FieldFormScreen extends StatefulWidget {
  const FieldFormScreen({super.key});

  @override
  State<FieldFormScreen> createState() => _FieldFormScreenState();
}

class _FieldFormScreenState extends State<FieldFormScreen> {
  final _name = TextEditingController();
  final _area = TextEditingController();
  final _soil = TextEditingController();
  String _crop = 'wheat';
  DateTime? _sowingDate;
  bool _saving = false;
  bool _invalid = false;
  bool _taskError = false;

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _soil.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _sowingDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) setState(() => _sowingDate = picked);
  }

  Future<void> _save() async {
    final area = double.tryParse(_area.text.trim());
    if (_name.text.trim().isEmpty ||
        _soil.text.trim().isEmpty ||
        area == null ||
        !area.isFinite ||
        area <= 0 ||
        _sowingDate == null) {
      setState(() => _invalid = true);
      return;
    }
    setState(() {
      _saving = true;
      _invalid = false;
    });
    final id = await fieldStore.add(
      name: _name.text.trim(),
      area: area,
      soilType: _soil.text.trim(),
      crop: _crop,
      sowingDate: _sowingDate!,
    );
    try {
      await taskStore.ensureForField(
        id,
        _name.text.trim(),
        _crop,
        _sowingDate!,
      );
      _taskError = false;
    } catch (_) {
      // The field stays saved; startup can retry task generation.
      _taskError = true;
    }
    if (!mounted) return;
    if (!_taskError) {
      Navigator.pop(context);
      return;
    }
    _name.clear();
    _area.clear();
    _soil.clear();
    setState(() {
      _sowingDate = null;
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cropNames = {
      'wheat': tr(context, 'Wheat', 'گندم'),
      'tomato': tr(context, 'Tomato', 'ٹماٹر'),
      'potato': tr(context, 'Potato', 'آلو'),
      'corn': tr(context, 'Corn', 'مکئی'),
    };
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Add field', 'کھیت شامل کریں'))),
      body: FarmList(
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: tr(context, 'Field name', 'کھیت کا نام'),
            ),
          ),
          TextField(
            controller: _area,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: tr(context, 'Area (acres)', 'رقبہ (ایکڑ)'),
            ),
          ),
          TextField(
            controller: _soil,
            decoration: InputDecoration(
              labelText: tr(context, 'Soil type', 'مٹی کی قسم'),
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: _crop,
            decoration: InputDecoration(labelText: tr(context, 'Crop', 'فصل')),
            items: [
              for (final entry in cropNames.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: (value) => setState(() => _crop = value ?? _crop),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _chooseDate,
            child: Text(
              _sowingDate == null
                  ? tr(
                      context,
                      'Choose sowing date',
                      'بوائی کی تاریخ منتخب کریں',
                    )
                  : '${_sowingDate!.year}-${_sowingDate!.month}-${_sowingDate!.day}',
            ),
          ),
          if (_invalid)
            Text(
              tr(
                context,
                'Fill every field and enter an area greater than zero.',
                'تمام خانے بھریں اور صفر سے زیادہ رقبہ درج کریں۔',
              ),
            ),
          if (_taskError)
            Text(
              tr(
                context,
                'Field saved, but tasks could not be created. Restart to retry.',
                'کھیت محفوظ ہوا، مگر کام نہ بن سکے۔ دوبارہ کھول کر کوشش کریں۔',
              ),
            ),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: Text(tr(context, 'Save field', 'کھیت محفوظ کریں')),
          ),
        ],
      ),
    );
  }
}
