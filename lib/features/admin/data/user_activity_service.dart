import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/auth_service.dart';
import 'device_info_service.dart';

/// Tracks lightweight per-user activity metadata under `users/{uid}` so an
/// admin can later see who signed up, from what device, and when they were
/// last active. Never checks or stores anything about who *is* an admin by
/// identity — that is a plain `isAdmin` boolean field set manually in the
/// Firebase console on the relevant user document.
class UserActivityService {
  static final _db = FirebaseFirestore.instance;

  static DocumentReference get _ref =>
      _db.collection('users').doc(AuthService.uid);

  static CollectionReference get _loginLogRef => _ref.collection('loginLog');

  static Future<void> recordSignUp() async {
    if (AuthService.isGuest) return;
    final device = await DeviceInfoService.collect();
    await _ref.set({
      'email': AuthService.currentUser?.email,
      'createdAt': FieldValue.serverTimestamp(),
      'lastActiveAt': FieldValue.serverTimestamp(),
      'device': device,
    }, SetOptions(merge: true));
    await _logEvent('sign_up', device);
  }

  static Future<void> recordActive() async {
    if (AuthService.isGuest) return;
    final device = await DeviceInfoService.collect();
    await _ref.set({
      'email': AuthService.currentUser?.email,
      'lastActiveAt': FieldValue.serverTimestamp(),
      'device': device,
    }, SetOptions(merge: true));
    await _logEvent('active', device);
  }

  static Future<void> _logEvent(
      String type, Map<String, dynamic> device) async {
    await _loginLogRef.add({
      'type': type,
      'timestamp': FieldValue.serverTimestamp(),
      'platform': device['platform'],
      'deviceModel': device['deviceModel'],
      'osVersion': device['osVersion'],
      'appVersion': device['appVersion'],
    });
  }
}
