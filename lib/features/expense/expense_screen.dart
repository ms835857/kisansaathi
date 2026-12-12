import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

import '../../core/contracts.dart';
import '../../core/language.dart';
import '../../core/services.dart';
import 'expense_calc.dart';
import 'expense_charts.dart';
import 'expense_config.dart';
import 'expense_summary.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _yieldController = TextEditingController();
  final _rateController = TextEditingController();

  late List<FieldCrop> _fields;
  String? _selectedField;
  String _selectedCategory = expenseCategories.keys.first;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fields = Services.fields.all();
    _selectedField = _fields.isNotEmpty ? _fields.first.fieldName : null;
    final saved = Hive.box(expenseBoxName).get(harvestRecordKey);
    if (saved is Map) {
      if (saved['yieldMaund'] != null) _yieldController.text = '${saved['yieldMaund']}';
      if (saved['saleRate'] != null) _rateController.text = '${saved['saleRate']}';
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _yieldController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  List<({dynamic key, Map<String, dynamic> data})> _readExpenses() {
    final box = Hive.box(expenseBoxName);
    return [
      for (final key in box.keys.toList().reversed)
        if (key != harvestRecordKey && box.get(key) is Map)
          (key: key, data: Map<String, dynamic>.from(box.get(key) as Map)),
    ];
  }

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) setState(() => _selectedDate = picked);
  }

  Future<void> _addExpense(String invalidMsg) async {
    final amount = parsePositiveDouble(_amountController.text);
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(invalidMsg)));
      return;
    }
    await Hive.box(expenseBoxName).add({
      'field': _selectedField ?? '',
      'category': _selectedCategory,
      'amount': amount,
      'date': _formatDate(_selectedDate),
      'note': _noteController.text.trim(),
    });
    _amountController.clear();
    _noteController.clear();
    if (mounted) setState(() {});
  }

  Future<void> _saveHarvest(String invalidMsg) async {
    final yieldMaund = parsePositiveDouble(_yieldController.text);
    final saleRate = parsePositiveDouble(_rateController.text);
    if (yieldMaund == null || saleRate == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(invalidMsg)));
      return;
    }
    await Hive.box(expenseBoxName).put(harvestRecordKey, {
      'yieldMaund': yieldMaund,
      'saleRate': saleRate,
    });
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final entries = _readExpenses();
    final maps = entries.map((e) => e.data).toList();
    final totalExpense = calcTotalExpense(maps);
    final harvest = Hive.box(expenseBoxName).get(harvestRecordKey);
    final yieldMaund = harvest is Map ? (harvest['yieldMaund'] as num?)?.toDouble() ?? 0.0 : 0.0;
    final saleRate = harvest is Map ? (harvest['saleRate'] as num?)?.toDouble() ?? 0.0 : 0.0;
    final revenue = calcRevenue(yieldMaund, saleRate);
    final profit = calcProfit(revenue, totalExpense);
    final invalidMsg = tr(context, 'Enter a valid amount greater than 0', 'صفر سے زیادہ درست رقم درج کریں');

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Expenses & Profit', 'اخراجات اور منافع'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProfitSummaryCard(totalExpense: totalExpense, revenue: revenue, profit: profit),
          const SizedBox(height: 12),
          Text(tr(context, 'Add expense', 'خرچ شامل کریں'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_fields.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: _selectedField,
              decoration: InputDecoration(labelText: tr(context, 'Field', 'کھیت'), border: const OutlineInputBorder()),
              items: [for (final f in _fields) DropdownMenuItem(value: f.fieldName, child: Text(f.fieldName))],
              onChanged: (v) => setState(() => _selectedField = v),
            ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,
            decoration: InputDecoration(labelText: tr(context, 'Category', 'زمرہ'), border: const OutlineInputBorder()),
            items: [
              for (final e in expenseCategories.entries)
                DropdownMenuItem(value: e.key, child: Text(tr(context, e.value.en, e.value.ur))),
            ],
            onChanged: (v) => setState(() => _selectedCategory = v!),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: tr(context, 'Amount (PKR)', 'رقم (روپے)'), border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text('${tr(context, 'Date', 'تاریخ')}: ${_formatDate(_selectedDate)}')),
              TextButton(onPressed: _pickDate, child: Text(tr(context, 'Change date', 'تاریخ بدلیں'))),
            ],
          ),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(labelText: tr(context, 'Note', 'نوٹ'), border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: () => _addExpense(invalidMsg), child: Text(tr(context, 'Save expense', 'خرچ محفوظ کریں'))),
          const Divider(height: 32),
          Text(tr(context, 'Harvest income', 'فصل کی آمدنی'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _yieldController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: tr(context, 'Yield (maund)', 'پیداوار (من)'), border: const OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _rateController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: tr(context, 'Rate / maund', 'نرخ فی من'), border: const OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: () => _saveHarvest(invalidMsg), child: Text(tr(context, 'Calculate profit', 'منافع معلوم کریں'))),
          const Divider(height: 32),
          ExpenseChartsSection(expenses: maps),
          const Divider(height: 32),
          ExpenseListSection(
            entries: entries,
            onDelete: (key) async {
              await Hive.box(expenseBoxName).delete(key);
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
    );
  }
}
