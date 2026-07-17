import 'package:shared_preferences/shared_preferences.dart';

/// Throttles how often a given feature key may fire, independent of how
/// often the user interacts with the surrounding form. State is persisted
/// so the cooldown survives app restarts.
class AiRateLimiter {
  static const Duration defaultCooldown = Duration(minutes: 2);

  static String _key(String feature) => 'ai_rate_limit_$feature';

  static Future<int> secondsRemaining(String feature,
      {Duration cooldown = defaultCooldown}) async {
    final prefs = await SharedPreferences.getInstance();
    final lastCallMs = prefs.getInt(_key(feature));
    if (lastCallMs == null) return 0;

    final elapsed = DateTime.now().millisecondsSinceEpoch - lastCallMs;
    final remainingMs = cooldown.inMilliseconds - elapsed;
    return remainingMs > 0 ? (remainingMs / 1000).ceil() : 0;
  }

  static Future<void> recordCall(String feature) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key(feature), DateTime.now().millisecondsSinceEpoch);
  }
}
