import 'package:shared_preferences/shared_preferences.dart';

/// Tracks a per-day usage quota for a feature key, persisted locally.
/// The quota resets automatically at the start of a new calendar day and
/// can be topped up (e.g. by watching a rewarded ad).
class AiDailyQuotaService {
  static const int dailyLimit = 5;

  static String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static String _dateKey(String feature) => 'ai_quota_date_$feature';
  static String _remainingKey(String feature) => 'ai_quota_remaining_$feature';

  static Future<int> _ensureFreshDay(
      SharedPreferences prefs, String feature, int limit) async {
    final today = _today();
    final storedDate = prefs.getString(_dateKey(feature));
    if (storedDate != today) {
      await prefs.setString(_dateKey(feature), today);
      await prefs.setInt(_remainingKey(feature), limit);
      return limit;
    }
    return prefs.getInt(_remainingKey(feature)) ?? limit;
  }

  static Future<int> remaining(String feature, {int limit = dailyLimit}) async {
    final prefs = await SharedPreferences.getInstance();
    return _ensureFreshDay(prefs, feature, limit);
  }

  static Future<int> consumeOne(String feature, {int limit = dailyLimit}) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await _ensureFreshDay(prefs, feature, limit);
    final updated = (current - 1).clamp(0, 1 << 30);
    await prefs.setInt(_remainingKey(feature), updated);
    return updated;
  }

  static Future<int> grantBonus(String feature,
      {int amount = 5, int limit = dailyLimit}) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await _ensureFreshDay(prefs, feature, limit);
    final updated = current + amount;
    await prefs.setInt(_remainingKey(feature), updated);
    return updated;
  }
}
