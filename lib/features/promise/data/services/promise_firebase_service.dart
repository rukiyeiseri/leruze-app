import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../auth/auth_service.dart';
import '../model/promise_model.dart';

class PromiseFirebaseService {
  static final _db = FirebaseFirestore.instance;

  static CollectionReference get _ref =>
      _db.collection('users').doc(AuthService.uid).collection('promises');

  static Future<List<Promise>> loadPromises() async {
    final snapshot = await _ref.orderBy('createdAt', descending: true).get();
    return snapshot.docs
        .map((doc) => Promise.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  static Future<void> addPromise(Promise promise) =>
      _ref.doc(promise.id).set(promise.toJson());

  static Future<void> setKept(String id, bool isKept) =>
      _ref.doc(id).update({'isKept': isKept});
}
