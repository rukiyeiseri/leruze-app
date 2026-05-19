import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../auth/auth_service.dart';
import '../model/goal_model.dart';

class GoalFirebaseService {
  static final _db = FirebaseFirestore.instance;

  static CollectionReference get _ref =>
      _db.collection('users').doc(AuthService.uid).collection('goals');

  static Future<void> saveGoal(Goal goal) =>
      _ref.doc(goal.id).set(goal.toJson());

  static Future<List<Goal>> loadGoals() async {
    final snapshot = await _ref.orderBy('createdAt', descending: true).get();
    return snapshot.docs
        .map((doc) => Goal.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  static Future<void> deleteGoal(String id) => _ref.doc(id).delete();
}
