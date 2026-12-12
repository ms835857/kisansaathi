import 'package:flutter/material.dart';

const String expenseBoxName = 'expenses';
const String harvestRecordKey = 'harvest_income';

// Category metadata lives here so forms, list labels, and PieChart colors match.
const Map<String, ({String en, String ur, Color color})> expenseCategories = {
  'seed': (en: 'Seed', ur: 'بیج', color: Colors.green),
  'fertilizer': (en: 'Fertilizer', ur: 'کھاد', color: Colors.teal),
  'spray': (en: 'Spray', ur: 'اسپرے', color: Colors.orange),
  'labour': (en: 'Labour', ur: 'مزدوری', color: Colors.blue),
  'water': (en: 'Water', ur: 'پانی', color: Colors.cyan),
  'other': (en: 'Other', ur: 'دیگر', color: Colors.purple),
};
