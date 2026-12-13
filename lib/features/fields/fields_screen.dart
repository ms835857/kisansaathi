import 'package:flutter/material.dart';

import '../../core/contracts.dart';
import '../../core/farm_ui.dart';
import '../../core/language.dart';
import '../../core/routes.dart';
import '../schedule/task_store.dart';
import 'field_form_screen.dart';
import 'field_store.dart';

String cropLabel(BuildContext context, String id) => switch (id) {
  'wheat' => tr(context, 'Wheat', 'گندم'),
  'tomato' => tr(context, 'Tomato', 'ٹماٹر'),
  'potato' => tr(context, 'Potato', 'آلو'),
  'corn' => tr(context, 'Maize', 'مکئی'),
  _ => id,
};

class FieldsScreen extends StatefulWidget {
  const FieldsScreen({super.key});
  @override
  State<FieldsScreen> createState() => _FieldsScreenState();
}

class _FieldsScreenState extends State<FieldsScreen> {
  Future<void> _open(Widget screen) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final fields = fieldStore.all();
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'My fields', 'میرے کھیت'))),
      bottomNavigationBar: const FarmNavigation(1),
      body: FarmList(
        children: [
          FarmHeading(
            tr(context, 'My fields', 'میرے کھیت'),
            detail: tr(
              context,
              'Manage crops and sowing dates.',
              'فصلوں اور بوائی کی تاریخوں کا ریکارڈ رکھیں۔',
            ),
          ),
          if (fields.isEmpty)
            FarmNotice(
              tr(context, 'No fields yet', 'ابھی کوئی کھیت درج نہیں'),
              detail: tr(
                context,
                'Add a field and a sowing date to see its crop tasks.',
                'فصل کے کام دیکھنے کے لیے کھیت اور بوائی کی تاریخ درج کریں۔',
              ),
            ),
          for (final field in fields)
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_florist),
                title: Text(field.fieldName),
                subtitle: Text(cropLabel(context, field.cropId)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(FieldDetailScreen(field: field)),
              ),
            ),
          FilledButton.icon(
            onPressed: () => _open(const FieldFormScreen()),
            icon: const Icon(Icons.add),
            label: Text(tr(context, 'Add field', 'کھیت شامل کریں')),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(context, Routes.cropGuide),
            child: Text(tr(context, 'Crop guide', 'فصلوں کی رہنمائی')),
          ),
        ],
      ),
    );
  }
}

class FieldDetailScreen extends StatelessWidget {
  const FieldDetailScreen({super.key, required this.field});
  final FieldCrop field;

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Delete field?', 'کھیت حذف کریں؟')),
        content: Text(
          tr(
            context,
            'Its tasks and reminders will also be removed.',
            'اس کے کام اور یاد دہانیاں بھی حذف ہو جائیں گی۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, 'Keep field', 'کھیت برقرار رکھیں')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr(context, 'Delete', 'حذف کریں')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await taskStore.removeField(field.id);
      await fieldStore.delete(field.id);
      if (context.mounted) Navigator.pop(context);
    } on Exception {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Builder(
            builder: (context) => Text(
              tr(
                context,
                'Could not delete the field.',
                'کھیت حذف نہیں ہو سکا۔',
              ),
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = fieldStore.details(field.id);
    final date = MaterialLocalizations.of(context)
        .formatFullDate(field.sowingDate);
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Field details', 'کھیت کی تفصیل')),
      ),
      body: FarmList(
        children: [
          FarmHeading(
            field.fieldName,
            detail: cropLabel(context, field.cropId),
          ),
          Row(
            children: [
              Expanded(
                child: FarmNotice(
                  tr(context, 'Area', 'رقبہ'),
                  detail: tr(
                    context,
                    "${data?['area'] ?? '–'} acres",
                    "${data?['area'] ?? '–'} ایکڑ",
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FarmNotice(
                  tr(context, 'Soil', 'مٹی'),
                  detail: data?['soilType']?.toString(),
                  warning: true,
                ),
              ),
            ],
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event),
              title: Text(tr(context, 'Sowing date', 'بوائی کی تاریخ')),
              subtitle: Text(date),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pushNamed(context, Routes.schedule),
            child: Text(tr(context, 'View schedule', 'شیڈول دیکھیں')),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(
              context,
              Routes.cropGuide,
              arguments: field.cropId,
            ),
            child: Text(tr(context, 'Crop guide', 'فصل کی رہنمائی')),
          ),
          OutlinedButton.icon(
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete_outline),
            label: Text(tr(context, 'Delete field', 'کھیت حذف کریں')),
          ),
        ],
      ),
    );
  }
}
