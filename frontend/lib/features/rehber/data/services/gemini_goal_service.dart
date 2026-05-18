import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../model/goal_ai_result.dart';

class GeminiGoalService {
  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  Future<GoalAiResult> analyzeGoal({
    required String goalName,
    required String goalCategory,
    required double monthlyIncome,
    required double targetMonthlyExpenses,
    required double actualMonthlyExpenses,
  }) async {
    // Specialized as a personal finance advisor for Turkish market
    final model = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: _apiKey,
      systemInstruction: Content.text(
        'Sen Türkiye\'de uzman bir kişisel finans danışmanısın. '
        'Birikim planlaması, bütçe yönetimi ve hedef odaklı finansal planlama '
        'konularında geniş deneyime sahipsin. Türkiye\'nin güncel ekonomik '
        'koşullarını, enflasyon etkisini ve perakende piyasa fiyatlarını '
        'yakından takip ediyorsun. Kullanıcılara gerçekçi, uygulanabilir ve '
        'kişiselleştirilmiş finansal tavsiyeler veriyorsun. '
        'Yanıtlarında TL bazlı hesaplamalar yapıyor, Türkiye piyasasına '
        'özgü veriler kullanıyorsun.',
      ),
    );

    final actualSavings = monthlyIncome - actualMonthlyExpenses;
    final targetSavings = monthlyIncome - targetMonthlyExpenses;
    final isUnderBudget = actualMonthlyExpenses <= targetMonthlyExpenses;
    final budgetDiff    = (targetMonthlyExpenses - actualMonthlyExpenses).abs();
    final budgetStatus  = isUnderBudget
        ? 'Hedef harcamanın ${budgetDiff.toStringAsFixed(0)} TL ALTINDA (olumlu)'
        : 'Hedef harcamanın ${budgetDiff.toStringAsFixed(0)} TL ÜSTÜNDE (dikkat)';

    final prompt = '''
KULLANICI FİNANSAL DURUMU:
- Aylık Net Gelir: ${monthlyIncome.toStringAsFixed(0)} TL
- Hedef Aylık Harcama: ${targetMonthlyExpenses.toStringAsFixed(0)} TL
- Bu Ayki Gerçek Harcama: ${actualMonthlyExpenses.toStringAsFixed(0)} TL
- Harcama Durumu: $budgetStatus
- Gerçek Aylık Tasarruf: ${actualSavings.toStringAsFixed(0)} TL
- Hedef Bazlı Tasarruf: ${targetSavings.toStringAsFixed(0)} TL

HEDEF:
- İstenen Ürün/Hedef: $goalName ($goalCategory)

GÖREVIN:
1. "$goalName" için Türkiye piyasasında güncel ortalama fiyatı tahmin et.
2. Gerçek harcama verisini baz alarak hedefe ulaşma süresini hesapla.
3. Hedef harcamanın altında/üstünde olmayı değerlendir.
4. Kullanıcıya özel tasarruf tavsiyeleri sun.

Yanıtı YALNIZCA şu JSON formatında ver, başka hiçbir şey yazma:
{
  "tahmini_fiyat": <TL cinsinden sayısal değer>,
  "fiyat_aciklamasi": "Türkiye piyasasındaki güncel fiyat tahmini ve gerekçesi",
  "sure_metin": "örn: 8 ay veya 1 yıl 4 ay",
  "aylik_tasarruf": ${actualSavings.toStringAsFixed(0)},
  "ana_tavsiye": "Kullanıcının harcama durumunu ve hedefe ulaşma stratejisini açıklayan 1-2 cümle",
  "ipuclari": [
    "Bu kullanıcının özel durumuna göre ipucu 1",
    "İpucu 2",
    "İpucu 3"
  ]
}
''';

    final response = await model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '';
    return _parseResponse(
      text, actualSavings, actualMonthlyExpenses, targetMonthlyExpenses, isUnderBudget,
    );
  }

  GoalAiResult _parseResponse(
    String text,
    double fallbackSavings,
    double actualExpenses,
    double targetExpenses,
    bool isUnderBudget,
  ) {
    try {
      final jsonStart = text.indexOf('{');
      final jsonEnd   = text.lastIndexOf('}');
      if (jsonStart == -1 || jsonEnd == -1) throw Exception('JSON bulunamadı');

      final data = jsonDecode(text.substring(jsonStart, jsonEnd + 1)) as Map<String, dynamic>;
      final tips = (data['ipuclari'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [];

      return GoalAiResult(
        estimatedPrice:        (data['tahmini_fiyat']   as num?)?.toDouble() ?? 0,
        priceExplanation:       data['fiyat_aciklamasi']?.toString() ?? '',
        durationText:           data['sure_metin']      ?.toString() ?? '-',
        monthlySavings:        (data['aylik_tasarruf']   as num?)?.toDouble() ?? fallbackSavings,
        actualMonthlyExpenses:  actualExpenses,
        targetMonthlyExpenses:  targetExpenses,
        isUnderBudget:          isUnderBudget,
        mainAdvice:             data['ana_tavsiye']     ?.toString() ?? '',
        tips:                   tips,
      );
    } catch (_) {
      return GoalAiResult(
        estimatedPrice:        0,
        priceExplanation:      '',
        durationText:          '-',
        monthlySavings:        fallbackSavings,
        actualMonthlyExpenses: actualExpenses,
        targetMonthlyExpenses: targetExpenses,
        isUnderBudget:         isUnderBudget,
        mainAdvice:            'Sonuç alınamadı, lütfen tekrar deneyin.',
        tips:                  [],
      );
    }
  }
}
