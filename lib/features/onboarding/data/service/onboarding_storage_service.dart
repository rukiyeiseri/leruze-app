import 'package:shared_preferences/shared_preferences.dart';

class OnboardingStorageService {
  static const String _onboardingKey = 'is_onboarding_completed';

  // Onboarding bitti mi buraları kontrol eder
  Future<bool> isCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  // Onboarding bittiğinde bu fonksiyon çağrılır ve yerel hafızaya kaydedilir
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }
}