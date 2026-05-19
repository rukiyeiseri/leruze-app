import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../auth/auth_service.dart';
import '../model/expense_analysis.dart';
import '../model/expense_model.dart';

class ExpenseFirebaseService {
  static final _db = FirebaseFirestore.instance;

  static CollectionReference get _ref =>
      _db.collection('users').doc(AuthService.uid).collection('expenses');

  static Future<List<Expense>> loadExpenses() async {
    final snapshot = await _ref.orderBy('date', descending: true).get();
    return snapshot.docs
        .map((doc) => Expense.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  static Future<void> addExpense(Expense expense) =>
      _ref.doc(expense.id).set(expense.toJson());

  static Future<void> saveAnalysis(
          String expenseId, ExpenseAnalysis analysis) =>
      _ref.doc(expenseId).update({'analysis': analysis.toJson()});

  static Future<void> deleteExpense(String id) => _ref.doc(id).delete();
}
