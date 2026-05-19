import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/auth_service.dart';

class ProfileService {
  static final _db = FirebaseFirestore.instance;

  static DocumentReference get _ref => _db
      .collection('users')
      .doc(AuthService.uid)
      .collection('data')
      .doc('profile');

  static Future<void> saveProfile({
    required String adSoyad,
    required int yas,
    required String medeniDurum,
    required double aylikGelir,
    required double krediLimiti,
    required double ortalamaHarcama,
    double haricGelir = 0,
  }) async {
    if (AuthService.isGuest) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_ad_soyad', adSoyad);
      await prefs.setInt('profile_yas', yas);
      await prefs.setString('profile_medeni_durum', medeniDurum);
      await prefs.setDouble('profile_aylik_gelir', aylikGelir);
      await prefs.setDouble('profile_kredi_limiti', krediLimiti);
      await prefs.setDouble('profile_ortalama_harcama', ortalamaHarcama);
      await prefs.setDouble('profile_haric_gelir', haricGelir);
    } else {
      await _ref.set({
        'adSoyad': adSoyad,
        'yas': yas,
        'medeniDurum': medeniDurum,
        'aylikGelir': aylikGelir,
        'krediLimiti': krediLimiti,
        'ortalamaHarcama': ortalamaHarcama,
        'haricGelir': haricGelir,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  static Future<bool> profileExists() async {
    if (AuthService.isGuest) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey('profile_ad_soyad');
    }
    final doc = await _ref.get();
    return doc.exists;
  }

  static Future<Map<String, dynamic>?> getProfile() async {
    if (AuthService.isGuest) {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey('profile_ad_soyad')) return null;
      return {
        'adSoyad': prefs.getString('profile_ad_soyad') ?? '',
        'yas': prefs.getInt('profile_yas') ?? 0,
        'medeniDurum': prefs.getString('profile_medeni_durum') ?? '',
        'aylikGelir': prefs.getDouble('profile_aylik_gelir') ?? 0.0,
        'krediLimiti': prefs.getDouble('profile_kredi_limiti') ?? 0.0,
        'ortalamaHarcama': prefs.getDouble('profile_ortalama_harcama') ?? 0.0,
        'haricGelir': prefs.getDouble('profile_haric_gelir') ?? 0.0,
      };
    }
    final doc = await _ref.get();
    return doc.exists ? doc.data() as Map<String, dynamic>? : null;
  }
}
