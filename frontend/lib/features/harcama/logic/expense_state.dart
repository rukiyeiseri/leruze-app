import '../data/model/expense_model.dart';

abstract class ExpenseState {}

class ExpenseInitial extends ExpenseState {}

class ExpenseLoaded extends ExpenseState {
  final List<Expense> expenses;

  ExpenseLoaded(this.expenses);

  double get currentMonthTotal {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get allTimeTotal => expenses.fold(0.0, (s, e) => s + e.amount);

  int get boycottCount => expenses.where((e) => e.isBoycotted).length;

  Map<String, double> get categoryTotals {
    final map = <String, double>{};
    for (final e in expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }

  List<Expense> expensesByMonth(int year, int month) => expenses
      .where((e) => e.date.year == year && e.date.month == month)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  /// Expenses that have been AI-analyzed.
  Iterable<Expense> get analyzedExpenses =>
      expenses.where((e) => e.analysis != null);

  ExpenseLoaded copyWith(List<Expense> expenses) => ExpenseLoaded(expenses);
}
