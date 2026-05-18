import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../data/model/expense_analysis.dart';
import '../data/model/expense_model.dart';
import '../data/services/expense_firebase_service.dart';
import '../../auth/auth_service.dart';
import 'expense_state.dart';

class ExpenseCubit extends Cubit<ExpenseState> {
  static const _key = 'harcamalar_v1';
  static const _uuid = Uuid();

  ExpenseCubit() : super(ExpenseInitial());

  Future<void> loadExpenses() async {
    if (!AuthService.isGuest) {
      final list = await ExpenseFirebaseService.loadExpenses();
      emit(ExpenseLoaded(list));
    } else {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_key) ?? [];
      final list = raw
          .map((s) => Expense.fromJson(json.decode(s) as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      emit(ExpenseLoaded(list));
    }
  }

  Future<void> addExpense({
    required String brandName,
    required double amount,
    required String category,
    required DateTime date,
    String notes = '',
    bool isBoycotted = false,
    String boycottReason = '',
    String imageUrl = '',
  }) async {
    final expense = Expense(
      id: _uuid.v4(),
      brandName: brandName,
      amount: amount,
      category: category,
      date: date,
      notes: notes,
      isBoycotted: isBoycotted,
      boycottReason: boycottReason,
      imageUrl: imageUrl,
    );
    final current = state;
    final list = current is ExpenseLoaded ? [...current.expenses] : <Expense>[];
    list.insert(0, expense);

    if (!AuthService.isGuest) {
      await ExpenseFirebaseService.addExpense(expense);
    } else {
      await _saveLocal(list);
    }
    emit(ExpenseLoaded(list));
  }

  Future<void> saveAnalysis(String expenseId, ExpenseAnalysis analysis) async {
    final current = state;
    if (current is! ExpenseLoaded) return;

    final updatedList = current.expenses.map((e) {
      return e.id == expenseId ? e.withAnalysis(analysis) : e;
    }).toList();

    if (!AuthService.isGuest) {
      await ExpenseFirebaseService.saveAnalysis(expenseId, analysis);
    } else {
      await _saveLocal(updatedList);
    }
    emit(ExpenseLoaded(updatedList));
  }

  Future<void> deleteExpense(String id) async {
    final current = state;
    if (current is! ExpenseLoaded) return;
    final list = current.expenses.where((e) => e.id != id).toList();

    if (!AuthService.isGuest) {
      await ExpenseFirebaseService.deleteExpense(id);
    } else {
      await _saveLocal(list);
    }
    emit(ExpenseLoaded(list));
  }

  Future<void> _saveLocal(List<Expense> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      list.map((e) => json.encode(e.toJson())).toList(),
    );
  }
}
