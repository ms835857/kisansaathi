import 'package:flutter/material.dart';

import '../../core/language.dart';
import '../../core/routes.dart';
import 'field_store.dart';
import '../schedule/task_store.dart';

class FieldsScreen extends StatefulWidget {
  const FieldsScreen({super.key});

  @override
  State<FieldsScreen> createState() => _FieldsScreenState();
}

class _FieldsScreenState extends State<FieldsScreen> {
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
    if (_name.text.trim().isEmpty || _soil.text.trim().isEmpty ||
        area == null || area <= 0 || _sowingDate == null) {
      setState(() => _invalid = true);
      return;
    }
    setState(() {
      _saving = true;
      _invalid = false;
    });
    final id = await fieldStore.add(
      name: _name.text.trim(), area: area, soilType: _soil.text.trim(),
      crop: _crop, sowingDate: _sowingDate!,
    );
    try {
      await taskStore.ensureForField(
          id, _name.text.trim(), _crop, _sowingDate!);
      _taskError = false;
    } catch (_) {
      // The field stays saved; startup can retry task generation.
      _taskError = true;
    }
    if (!mounted) return;
    _name.clear();
    _area.clear();
    _soil.clear();
    setState(() {
      _sowingDate = null;
      _saving = false;
    });
  }

  Future<void> _deleteField(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(dialogContext, 'Delete field?', 'کھیت حذف کریں؟')),
        content: Text(tr(dialogContext,
            'Its tasks and reminders will also be removed.',
            'اس کے کام اور یاد دہانیاں بھی حذف ہو جائیں گی۔')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(tr(dialogContext, 'Cancel', 'منسوخ کریں'))),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(tr(dialogContext, 'Delete', 'حذف کریں'))),
        ],
      ),
    );
    if (confirmed != true) return;
    await taskStore.removeField(id);
    await fieldStore.delete(id);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final fields = fieldStore.all();
    final cropNames = {
      'wheat': tr(context, 'Wheat', 'گندم'),
      'tomato': tr(context, 'Tomato', 'ٹماٹر'),
      'potato': tr(context, 'Potato', 'آلو'),
      'corn': tr(context, 'Corn', 'مکئی'),
    };
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'My fields', 'میرے کھیت'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _name, decoration: InputDecoration(
            labelText: tr(context, 'Field name', 'کھیت کا نام'))),
          TextField(controller: _area, keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: tr(context,
              'Area (acres)', 'رقبہ (ایکڑ)'))),
          TextField(controller: _soil, decoration: InputDecoration(
            labelText: tr(context, 'Soil type', 'مٹی کی قسم'))),
          DropdownButtonFormField<String>(
            initialValue: _crop,
            decoration: InputDecoration(labelText: tr(context, 'Crop', 'فصل')),
            items: [for (final entry in cropNames.entries)
              DropdownMenuItem(value: entry.key, child: Text(entry.value))],
            onChanged: (value) => setState(() => _crop = value ?? _crop),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _chooseDate,
            child: Text(_sowingDate == null
                ? tr(context, 'Choose sowing date', 'بوائی کی تاریخ منتخب کریں')
                : '${_sowingDate!.year}-${_sowingDate!.month}-${_sowingDate!.day}'),
          ),
          if (_invalid) Text(tr(context,
            'Fill every field and enter an area greater than zero.',
            'تمام خانے بھریں اور صفر سے زیادہ رقبہ درج کریں۔')),
          if (_taskError) Text(tr(context,
            'Field saved, but tasks could not be created. Restart to retry.',
            'کھیت محفوظ ہوا، مگر کام نہ بن سکے۔ دوبارہ کھول کر کوشش کریں۔')),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: Text(tr(context, 'Save field', 'کھیت محفوظ کریں')),
          ),
          const Divider(),
          Text(tr(context, 'Saved fields', 'محفوظ شدہ کھیت')),
          if (fields.isEmpty) Text(tr(context, 'No fields yet', 'ابھی کوئی کھیت نہیں')),
          for (final field in fields)
            ListTile(
              title: Text(field.fieldName),
              subtitle: Text('${cropNames[field.cropId]} • '
                  '${fieldStore.details(field.id)?['area']} '
                  '${tr(context, 'acres', 'ایکڑ')}'),
              onTap: () => Navigator.pushNamed(context, Routes.cropGuide,
                  arguments: field.cropId),
              trailing: IconButton(
                tooltip: tr(context, 'Delete field', 'کھیت حذف کریں'),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteField(field.id),
              ),
            ),
        ],
      ),
    );
  }
}
