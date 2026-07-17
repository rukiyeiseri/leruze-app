import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/auth_service.dart';
import 'models/admin_user_summary.dart';

/// Admin status is resolved purely from an `isAdmin` boolean field on the
/// signed-in user's own `users/{uid}` document — set manually in the
/// Firebase console for whichever account should have access. No account
/// identity is ever checked in code.
class AdminService {
  static final _db = FirebaseFirestore.instance;

  static Future<bool> isCurrentUserAdmin() async {
    if (AuthService.isGuest) return false;
    final doc = await _db.collection('users').doc(AuthService.uid).get();
    return doc.data()?['isAdmin'] == true;
  }

  static Future<List<AdminUserSummary>> fetchAllUsersSummary() async {
    final usersSnap = await _db.collection('users').get();

    final summaries = await Future.wait(usersSnap.docs.map((userDoc) async {
      final uid = userDoc.id;
      final base = _db.collection('users').doc(uid);

      final results = await Future.wait([
        base.collection('data').doc('profile').get(),
        base.collection('goals').count().get(),
        base.collection('expenses').count().get(),
        base.collection('promises').count().get(),
      ]);

      final profileDoc = results[0] as DocumentSnapshot;
      final goalCount = (results[1] as AggregateQuerySnapshot).count ?? 0;
      final expenseCount = (results[2] as AggregateQuerySnapshot).count ?? 0;
      final promiseCount = (results[3] as AggregateQuerySnapshot).count ?? 0;

      return AdminUserSummary.fromParts(
        uid: uid,
        userData: userDoc.data(),
        profileData: profileDoc.exists
            ? profileDoc.data() as Map<String, dynamic>?
            : null,
        goalCount: goalCount,
        expenseCount: expenseCount,
        promiseCount: promiseCount,
      );
    }));

    summaries.sort((a, b) {
      final aTime = a.lastActiveAt;
      final bTime = b.lastActiveAt;
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });

    return summaries;
  }

  static Future<List<Map<String, dynamic>>> fetchLoginLog(String uid,
      {int limit = 20}) async {
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('loginLog')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snap.docs.map((d) => d.data()).toList();
  }
}
