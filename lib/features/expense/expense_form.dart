import 'package:flutter/material.dart';

import '../../core/contracts.dart';
import '../../core/farm_ui.dart';
import '../../core/language.dart';

List<String> expenseCategories(BuildContext context) => [
  tr(context, 'Seed', 'بیج'),
  tr(context, 'Fertilizer', 'کھاد'),
  tr(context, 'Spray', 'اسپرے'),
  tr(context, 'Labour', 'مزدوری'),
  tr(context, 'Water', 'پانی'),
  tr(context, 'Other', 'دیگر'),
];

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key, required this.fields, this.income = false});
  final List<FieldCrop> fields;
  final bool income;

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _rate = TextEditingController();
  final _note = TextEditingController();
  String? _field;
  int _category = 0;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    _note.dispose();
    super.dispose();
  }

  double? _positive(String? value) {
    final number = double.tryParse(value?.trim() ?? '');
    return number != null && number.isFinite && number > 0 ? number : null;
  }

  @override
  Widget build(BuildContext context) {
    final income = widget.income;
    final categories = expenseCategories(context);
    final revenue =
        (_positive(_amount.text) ?? 0) * (_positive(_rate.text) ?? 0);
    final invalid = tr(
      context,
      'Enter a number above zero.',
      'صفر سے زیادہ رقم درج کریں۔',
    );
    Widget number(TextEditingController controller, String label) =>
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          validator: (value) => _positive(value) == null ? invalid : null,
          onChanged: income ? (_) => setState(() {}) : null,
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          income
              ? tr(context, 'Harvest income', 'فصل کی آمدنی')
              : tr(context, 'Add expense', 'خرچ درج کریں'),
        ),
      ),
      body: Form(
        key: _form,
        child: FarmList(
          eager: true,
          children: [
            if (!income) ...[
              DropdownButtonFormField<String>(
                initialValue: _field,
                decoration: InputDecoration(
                  labelText: tr(context, 'Field', 'کھیت'),
                ),
                items: [
                  for (final field in widget.fields)
                    DropdownMenuItem(
                      value: field.id,
                      child: Text(field.fieldName),
                    ),
                ],
                onChanged: (value) => _field = value,
                validator: (value) => value == null
                    ? tr(context, 'Choose a field.', 'کھیت منتخب کریں۔')
                    : null,
              ),
              if (widget.fields.isEmpty)
                FarmNotice(
                  tr(
                    context,
                    'Add a field before recording an expense.',
                    'خرچ درج کرنے سے پہلے کھیت شامل کریں۔',
                  ),
                ),
              DropdownButtonFormField<int>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: tr(context, 'Category', 'خرچ کی قسم'),
                ),
                items: [
                  for (var i = 0; i < categories.length; i++)
                    DropdownMenuItem(value: i, child: Text(categories[i])),
                ],
                onChanged: (value) {
                  if (value != null) _category = value;
                },
              ),
            ],
            number(
              _amount,
              income
                  ? tr(context, 'Yield (maunds)', 'پیداوار (من)')
                  : tr(context, 'Amount (PKR)', 'رقم (روپے)'),
            ),
            if (income) ...[
              number(
                _rate,
                tr(
                  context,
                  'Sale rate (PKR per maund)',
                  'فروخت کا نرخ (روپے فی من)',
                ),
              ),
              FarmNotice(
                tr(context, 'Estimated revenue', 'متوقع آمدنی'),
                detail: revenue.isFinite
                    ? tr(
                        context,
                        'Rs ${revenue.toStringAsFixed(2)}',
                        '${revenue.toStringAsFixed(2)} روپے',
                      )
                    : invalid,
              ),
            ] else ...[
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  MaterialLocalizations.of(context).formatMediumDate(_date),
                ),
                onPressed: () async {
                  final chosen = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (mounted && chosen != null) setState(() => _date = chosen);
                },
              ),
              TextFormField(
                controller: _note,
                decoration: InputDecoration(
                  labelText: tr(context, 'Note (optional)', 'نوٹ (اختیاری)'),
                ),
              ),
            ],
            FilledButton(
              onPressed: () {
                if (!_form.currentState!.validate() || !revenue.isFinite) {
                  return;
                }
                Navigator.pop<Map>(context, {
                  'type': income ? 'income' : 'expense',
                  'amount': income ? revenue : _positive(_amount.text)!,
                  'date': _date.toIso8601String(),
                  if (!income) ...{
                    'field': widget.fields
                        .firstWhere((field) => field.id == _field)
                        .fieldName,
                    'category': _category,
                    'note': _note.text.trim(),
                  },
                });
              },
              child: Text(
                income
                    ? tr(context, 'Save income', 'آمدنی محفوظ کریں')
                    : tr(context, 'Save expense', 'خرچ محفوظ کریں'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
