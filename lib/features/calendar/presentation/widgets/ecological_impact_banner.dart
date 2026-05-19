import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/sustainability_calc.dart';
import '../../../harcama/data/model/expense_model.dart';

class EcologicalImpactBanner extends StatelessWidget {
  final List<Expense> expenses;

  const EcologicalImpactBanner({
    super.key,
    required this.expenses,
  });

  @override
  Widget build(BuildContext context) {
    final analyzed = expenses.where((e) => e.analysis != null).toList();
    final analyzedCount = analyzed.length;
    final totalCount = expenses.length;

    final totalCarbon = analyzed.fold(0.0, (s, e) => s + e.analysis!.carbonKg);
    final totalWater  = analyzed.fold(0.0, (s, e) => s + e.analysis!.waterLitres);
    final totalLand   = analyzed.fold(0.0, (s, e) => s + e.analysis!.landM2);
    final boycottCount = expenses.where((e) => e.isBoycotted).length;

    final hasAiData = analyzedCount > 0;
    final status = expenses.isEmpty
        ? _CarbonStatus.empty
        : (!hasAiData ? _CarbonStatus.noAi : _carbonStatus(totalCarbon));

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: status.bgColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(status.emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ekolojik Etki',
                          style: TextStyle(
                              color: status.mutedColor,
                              fontSize: 14,
                              letterSpacing: 0.5)),
                      const SizedBox(height: 2),
                      Text(status.label,
                          style: TextStyle(
                              color: status.textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        status.message(totalCarbon, boycottCount),
                        style: TextStyle(
                            color: status.mutedColor,
                            fontSize: 14,
                            height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hasAiData) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  _MetricChip(
                    emoji: '💨',
                    label: 'Karbon',
                    value: SustainabilityCalc.formatCarbon(totalCarbon),
                    color: status.textColor,
                    bgColor: status.chipBg,
                  ),
                  const SizedBox(width: 8),
                  _MetricChip(
                    emoji: '💧',
                    label: 'Su',
                    value: SustainabilityCalc.formatWater(totalWater),
                    color: status.textColor,
                    bgColor: status.chipBg,
                  ),
                  const SizedBox(width: 8),
                  _MetricChip(
                    emoji: '🌱',
                    label: 'Arazi',
                    value: SustainabilityCalc.formatLand(totalLand),
                    color: status.textColor,
                    bgColor: status.chipBg,
                  ),
                ],
              ),
              if (analyzedCount < totalCount) ...[
                const SizedBox(height: 10),
                Text(
                  '$analyzedCount/$totalCount harcama AI ile analiz edildi',
                  style: TextStyle(
                      color: status.mutedColor, fontSize: 13, height: 1.3),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  static _CarbonStatus _carbonStatus(double kg) {
    if (kg < 5)  return _CarbonStatus.veryLow;
    if (kg < 20) return _CarbonStatus.low;
    if (kg < 50) return _CarbonStatus.medium;
    return        _CarbonStatus.high;
  }
}

// ── Yardımcı sınıflar ─────────────────────────────────────────────────────────

class _CarbonStatus {
  final String emoji;
  final String label;
  final Color bgColor;
  final Color textColor;
  final Color mutedColor;
  final Color chipBg;
  final String Function(double carbon, int boycottCount) message;

  const _CarbonStatus({
    required this.emoji,
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.mutedColor,
    required this.chipBg,
    required this.message,
  });

  static final empty = _CarbonStatus(
    emoji: '♻️',
    label: 'Veri Yok',
    bgColor: AppColors.primary,
    textColor: AppColors.surface,
    mutedColor: AppColors.onPrimaryMuted,
    chipBg: Colors.white12,
    message: (_, __) => 'Bu ay henüz harcama kaydı yok.',
  );

  static final noAi = _CarbonStatus(
    emoji: '🤖',
    label: 'AI Analizi Bekleniyor',
    bgColor: AppColors.primary,
    textColor: AppColors.surface,
    mutedColor: AppColors.onPrimaryMuted,
    chipBg: Colors.white12,
    message: (_, __) =>
        'Harcamalarını analiz etmek için aktivite sayfasında "AI Analiz" butonuna dokun.',
  );

  static final veryLow = _CarbonStatus(
    emoji: '🌿',
    label: 'Çok Düşük Karbon',
    bgColor: AppColors.ecoGreen,
    textColor: Colors.white,
    mutedColor: Colors.white70,
    chipBg: const Color(0xFF005C3E), // koyu zümrüt → beyaz metin okunur
    message: (c, b) => b > 0
        ? '$b boykot markayla harcama var. Karbon ayak izin çok düşük, harika!'
        : 'Bu ay çok az karbon ürettin. Sürdürülebilir bir ay geçiriyorsun!',
  );

  static final low = _CarbonStatus(
    emoji: '♻️',
    label: 'Düşük Karbon',
    bgColor: AppColors.primary,
    textColor: AppColors.surface,
    mutedColor: AppColors.onPrimaryMuted,
    chipBg: Colors.white12,
    message: (c, b) => b > 0
        ? '$b boykot marka harcaman var. Karbon ayak izin düşük seviyede.'
        : 'Karbon ayak izin düşük seviyede. Bilinçli tüketim devam ediyor.',
  );

  static final medium = _CarbonStatus(
    emoji: '⚠️',
    label: 'Orta Karbon',
    bgColor: AppColors.warningYellowLight,
    textColor: const Color(0xFF4A2E00), // koyu kahve → sarı zemin üstünde okunur
    mutedColor: const Color(0xFF6B4400),
    chipBg: const Color(0xFFD4980A), // koyu amber → koyu metin ile kontrast
    message: (c, b) => b > 0
        ? '$b boykot marka dahil ${c.toStringAsFixed(1)} kg karbon. Daha sürdürülebilir seçimler yapabilirsin.'
        : '${c.toStringAsFixed(1)} kg karbon üretildi. Harcamalarını gözden geçirmeyi düşün.',
  );

  static final high = _CarbonStatus(
    emoji: '🔴',
    label: 'Yüksek Karbon',
    bgColor: AppColors.boycottRedLight,
    textColor: const Color(0xFFAA0030), // koyu kırmızı → açık pembe zeminde okunur
    mutedColor: const Color(0xFF880025),
    chipBg: const Color(0xFFFFB3C6), // açık pembe chip
    message: (c, b) => b > 0
        ? '$b boykot marka dahil ${c.toStringAsFixed(1)} kg karbon. Harcamalarını azaltmayı düşün.'
        : '${c.toStringAsFixed(1)} kg yüksek karbon. Bu ayı değerlendirip önlem al.',
  );
}

class _MetricChip extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color color;
  final Color bgColor;

  const _MetricChip({
    required this.emoji,
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$emoji  $label',
                style: TextStyle(
                    fontSize: 12,
                    color: color.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(value,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: color)),
          ],
        ),
      ),
    );
  }
}
