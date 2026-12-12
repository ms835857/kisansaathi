// Pure calculation helpers kept separate from UI for easy checking and viva clarity.

double? parsePositiveDouble(String raw) {
  final value = double.tryParse(raw.trim());
  if (value == null || value <= 0) return null;
  return value;
}

double calcTotalExpense(List<Map<String, dynamic>> expenses) {
  var total = 0.0;
  for (final item in expenses) {
    total += (item['amount'] as num?)?.toDouble() ?? 0.0;
  }
  return total;
}

double calcRevenue(double yieldMaund, double saleRate) => yieldMaund * saleRate;

double calcProfit(double revenue, double totalExpense) =>
    revenue - totalExpense;

Map<String, double> groupExpensesByCategory(
  List<Map<String, dynamic>> expenses,
) {
  final totals = <String, double>{};
  for (final item in expenses) {
    final category = (item['category'] as String?) ?? 'other';
    final amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
    if (amount <= 0) continue;
    totals[category] = (totals[category] ?? 0.0) + amount;
  }
  return totals;
}

Map<String, double> groupExpensesByMonth(List<Map<String, dynamic>> expenses) {
  final totals = <String, double>{};
  for (final item in expenses) {
    final date = (item['date'] as String?) ?? '';
    // Expects YYYY-MM-DD; falls back safely if a date string is shorter.
    final month = date.length >= 7 ? date.substring(0, 7) : 'unknown';
    final amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
    if (amount <= 0) continue;
    totals[month] = (totals[month] ?? 0.0) + amount;
  }

  final sortedKeys = totals.keys.toList()..sort();
  return {for (final k in sortedKeys) k: totals[k]!};
}
