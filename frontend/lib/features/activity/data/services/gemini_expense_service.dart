import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../harcama/data/model/expense_model.dart';
import '../model/expense_ai_result.dart';

class GeminiExpenseService {
  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  Future<ExpenseAiResult> analyzeExpense(Expense expense) async {
    final boycottFirmalar = await _loadBoycottFirmalar();
    final boycottDedektif = await _loadBoycottDedektif();

    final allBoycotted = _buildBoycottSet(boycottFirmalar, boycottDedektif);

    final isBoycotted =
        expense.isBoycotted || _isInBoycottSet(expense.brandName, allBoycotted);

    final alternatives = isBoycotted
        ? _findAlternatives(expense.brandName, boycottDedektif)
            .where((a) => !_isInBoycottSet(a, allBoycotted))
            .take(5)
            .toList()
        : <String>[];

    // Specialized as an environmental scientist & consumer sustainability expert
    final model = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: _apiKey,
      systemInstruction: Content.text(
        'Sen deneyimli bir çevre bilimci ve sürdürülebilir tüketim uzmanısın. '
        'Türkiye tüketim kalıpları, su ayakizi, karbon emisyonları, arazi kullanımı '
        've ekosistem hizmetleri konularında derin uzmanlığa sahipsin. '
        'Ayrıca Türkiye perakende pazarında ürün fiyatlandırması hakkında güncel '
        'bilgiye sahipsin ve tüketicilere hem çevre hem de bütçe açısından en iyi '
        'alternatifleri önerme konusunda yetkinsin. '
        'Yanıtlarını her zaman gerçekçi, ölçülebilir verilerle destekle.',
      ),
    );

    final altLine = alternatives.isEmpty
        ? ''
        : '- Doğrulanmış Boykot Dışı Alternatifler: ${alternatives.join(", ")}';

    final prompt = '''
HARCAMA BİLGİSİ:
- Marka: ${expense.brandName}
- Kategori: ${expense.category}
- Tutar: ${expense.amount.toStringAsFixed(0)} TL
- Boykot Durumu: ${isBoycotted ? "BOYKOT kapsamında" : "Boykot değil"}
$altLine

GÖREV:
1. Bu harcamanın çevresel etkisini (su, karbon, arazi, ağaç) gerçekçi verilerle hesapla.
2. ${alternatives.isNotEmpty ? 'Her alternatif için çevresel VE fiyat farkını yüzde olarak hesapla (negatif = daha az/ucuz = daha iyi).' : ''}
3. ${alternatives.isNotEmpty ? 'Alternatife geçmenin finansal avantajını 1 cümleyle özetle.' : ''}
4. Kısa 3 çevre dostu ipucu ver.

Yanıtı YALNIZCA şu JSON formatında ver, başka hiçbir şey yazma:
{
  "su_litre": <sayı>,
  "karbon_kg": <sayı>,
  "arazi_m2": <sayı>,
  "agac_adet": <sayı (1 ağaç = 22 kg CO2/yıl)>,
  "ozet": "tek cümle çevresel değerlendirme",
  "finansal_ozet": "${alternatives.isNotEmpty ? 'alternatife geçmenin finansal avantajını açıklayan 1 cümle' : ''}",
  "alternatifler": [
    {
      "marka": "marka adı",
      "su_fark_pct": <-100 ile +100>,
      "karbon_fark_pct": <sayı>,
      "arazi_fark_pct": <sayı>,
      "agac_fark_pct": <sayı>,
      "fiyat_fark_pct": <sayı, negatif = daha ucuz>
    }
  ],
  "ipuclari": ["ipucu 1", "ipucu 2", "ipucu 3"]
}
''';

    final response = await model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '';
    debugPrint(text);
    return _parseResponse(text, expense);
  }

  ExpenseAiResult _parseResponse(String text, Expense expense) {
    try {
      final jsonStart = text.indexOf('{');
      final jsonEnd = text.lastIndexOf('}');
      if (jsonStart == -1 || jsonEnd == -1) throw Exception('JSON not found');

      final data =
          jsonDecode(text.substring(jsonStart, jsonEnd + 1)) as Map<String, dynamic>;

      final alts = ((data['alternatifler'] as List<dynamic>?) ?? [])
          .map((a) => AlternativeBrand(
                name: a['marka']?.toString() ?? '',
                waterDiffPct: (a['su_fark_pct'] as num?)?.toDouble() ?? 0,
                carbonDiffPct: (a['karbon_fark_pct'] as num?)?.toDouble() ?? 0,
                landDiffPct: (a['arazi_fark_pct'] as num?)?.toDouble() ?? 0,
                treesDiffPct: (a['agac_fark_pct'] as num?)?.toDouble() ?? 0,
                priceDiffPct: (a['fiyat_fark_pct'] as num?)?.toDouble() ?? 0,
              ))
          .where((a) => a.name.isNotEmpty)
          .toList();

      final tips = ((data['ipuclari'] as List<dynamic>?) ?? [])
          .map((e) => e.toString())
          .toList();

      return ExpenseAiResult(
        waterLitres: (data['su_litre'] as num?)?.toDouble() ?? expense.waterFootprint,
        carbonKg: (data['karbon_kg'] as num?)?.toDouble() ?? expense.carbon,
        landM2: (data['arazi_m2'] as num?)?.toDouble() ?? expense.landUse,
        treesCount: (data['agac_adet'] as num?)?.toDouble() ?? expense.carbon / 22,
        ecoSummary: data['ozet']?.toString() ?? '',
        financialSummary: data['finansal_ozet']?.toString() ?? '',
        alternatives: alts,
        tips: tips,
      );
    } catch (_) {
      return ExpenseAiResult(
        waterLitres: expense.waterFootprint,
        carbonKg: expense.carbon,
        landM2: expense.landUse,
        treesCount: expense.carbon / 22,
        ecoSummary: 'Analiz tamamlanamadı.',
        alternatives: [],
        tips: [],
      );
    }
  }

  Future<List<Map<String, dynamic>>> _loadBoycottFirmalar() async {
    final raw = await rootBundle.loadString('assets/data/boykot_firmalar.json');
    return (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> _loadBoycottDedektif() async {
    final raw = await rootBundle.loadString('assets/data/boykot_dedektif.json');
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Set<String> _buildBoycottSet(
    List<Map<String, dynamic>> firmalar,
    Map<String, dynamic> dedektif,
  ) {
    final result = <String>{};
    for (final item in firmalar) {
      result.add(_clean(item['firma_adi'] as String? ?? ''));
    }
    for (final cat in dedektif.values) {
      for (final item in (cat as List<dynamic>)) {
        final rawName = item['firma_adi'] as String? ?? '';
        for (final part in rawName.split('\n')) {
          final c = _clean(part);
          if (c.length > 2 &&
              c != 'boykot listesinde' &&
              c != 'şüpheli' &&
              c != 'sepheli') {
            result.add(c);
          }
        }
      }
    }
    return result;
  }

  List<String> _findAlternatives(
      String brandName, Map<String, dynamic> dedektif) {
    final brand = _clean(brandName);
    for (final cat in dedektif.values) {
      for (final item in (cat as List<dynamic>)) {
        final rawName = _clean(item['firma_adi'] as String? ?? '');
        if (_fuzzyMatch(rawName, brand)) {
          final altStr = item['alternatif_adi'] as String? ?? '';
          return altStr
              .split('|')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        }
      }
    }
    return [];
  }

  bool _isInBoycottSet(String name, Set<String> boycotted) {
    final n = _clean(name);
    if (n.length < 3) return false;
    for (final b in boycotted) {
      if (b.length < 3) continue;
      if (n == b || n.contains(b) || b.contains(n)) return true;
    }
    return false;
  }

  bool _fuzzyMatch(String a, String b) {
    if (a.contains(b) || b.contains(a)) return true;
    for (final part in a.split('\n').map(_clean)) {
      if (part.length > 2 && (part.contains(b) || b.contains(part))) {
        return true;
      }
    }
    return false;
  }

  String _clean(String s) => s.toLowerCase().trim();
}
