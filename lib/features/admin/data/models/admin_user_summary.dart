import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUserSummary {
  final String uid;
  final String email;
  final String adSoyad;
  final DateTime? createdAt;
  final DateTime? lastActiveAt;
  final int goalCount;
  final int expenseCount;
  final int promiseCount;
  final String platform;
  final String deviceModel;
  final String osVersion;
  final String appVersion;

  AdminUserSummary({
    required this.uid,
    required this.email,
    required this.adSoyad,
    required this.createdAt,
    required this.lastActiveAt,
    required this.goalCount,
    required this.expenseCount,
    required this.promiseCount,
    required this.platform,
    required this.deviceModel,
    required this.osVersion,
    required this.appVersion,
  });

  static DateTime? _toDate(dynamic value) =>
      value is Timestamp ? value.toDate() : null;

  factory AdminUserSummary.fromParts({
    required String uid,
    required Map<String, dynamic> userData,
    Map<String, dynamic>? profileData,
    required int goalCount,
    required int expenseCount,
    required int promiseCount,
  }) {
    final device = userData['device'] as Map<String, dynamic>?;
    return AdminUserSummary(
      uid: uid,
      email: (userData['email'] as String?) ?? '',
      adSoyad: (profileData?['adSoyad'] as String?) ?? 'İsimsiz Kullanıcı',
      createdAt: _toDate(userData['createdAt']),
      lastActiveAt: _toDate(userData['lastActiveAt']),
      goalCount: goalCount,
      expenseCount: expenseCount,
      promiseCount: promiseCount,
      platform: (device?['platform'] as String?) ?? 'Bilinmiyor',
      deviceModel: (device?['deviceModel'] as String?) ?? 'Bilinmiyor',
      osVersion: (device?['osVersion'] as String?) ?? 'Bilinmiyor',
      appVersion: (device?['appVersion'] as String?) ?? 'Bilinmiyor',
    );
  }
}
