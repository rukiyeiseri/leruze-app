import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/logic/expense_state.dart';

class CarbonBanner extends StatelessWidget {
  final ExpenseLoaded state;
  const CarbonBanner({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final analyzed = state.analyzedExpenses.toList();
    final totalCarbonKg =
        analyzed.fold(0.0, (s, e) => s + e.analysis!.carbonKg);
    final monthCarbonKg = analyzed
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (s, e) => s + e.analysis!.carbonKg);
    final displayKg = monthCarbonKg > 0 ? monthCarbonKg : totalCarbonKg;
    final carbonTons = displayKg / 1000;
    final isCurrentMonth = monthCarbonKg > 0;

    // Determine status from the most recently analyzed expense's AI rating
    final sortedAnalyzed = analyzed.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final latestRating = sortedAnalyzed.isNotEmpty
        ? (sortedAnalyzed.first.analysis?.statusRating ?? 0)
        : 0;
    // 0=unknown → same kg thresholds as calendar for consistency
    // 1=iyi, 2=orta, 3=dikkat
    final statusLevel = latestRating > 0
        ? latestRating
        : (displayKg < 5 ? 1 : displayKg < 50 ? 2 : 3);
    final aiSummary = sortedAnalyzed.isNotEmpty
        ? (sortedAnalyzed.first.analysis?.ecoSummary ?? '')
        : '';

    // Format all 3 units
    final grams = displayKg * 1000;
    final gramsStr = grams < 10
        ? grams.toStringAsFixed(2)
        : grams < 1000
            ? grams.toStringAsFixed(0)
            : '${(grams / 1000).toStringAsFixed(1)}K';
    final kgStr = displayKg.toStringAsFixed(3);
    final tonStr = carbonTons < 0.001
        ? carbonTons.toStringAsFixed(6)
        : carbonTons < 0.1
            ? carbonTons.toStringAsFixed(4)
            : carbonTons.toStringAsFixed(3);

    // Chip appearance by statusLevel
    final Color chipBg;
    final Color chipFg;
    final IconData chipIcon;
    final String chipLabel;
    switch (statusLevel) {
      case 1:
        chipBg = AppColors.ecoGreen.withValues(alpha: 0.25);
        chipFg = AppColors.ecoGreen;
        chipIcon = Icons.check_circle_outline_rounded;
        chipLabel = 'İyi Durumda';
      case 2:
        chipBg = AppColors.warningYellow.withValues(alpha: 0.30);
        chipFg = AppColors.warningYellow;
        chipIcon = Icons.info_outline_rounded;
        chipLabel = 'Orta Düzey';
      default:
        chipBg = AppColors.boycottRed.withValues(alpha: 0.25);
        chipFg = AppColors.boycottRed;
        chipIcon = Icons.warning_amber_rounded;
        chipLabel = 'Dikkat';
    }
    final isGood = statusLevel == 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Başlık + durum chip ──────────────────────────────────────
            Row(
              children: [
                const Text(
                  'TOPLAM KARBON AYAK İZİ',
                  style: TextStyle(
                    color: AppColors.onPrimaryMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(chipIcon, size: 13, color: chipFg),
                      const SizedBox(width: 4),
                      Text(
                        chipLabel,
                        style: TextStyle(
                          color: chipFg,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── 3 birim yan yana ────────────────────────────────────────
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _UnitColumn(value: gramsStr, unit: 'gram/ay'),
                  _VerticalDivider(),
                  _UnitColumn(value: kgStr, unit: 'kg/ay'),
                  _VerticalDivider(),
                  _UnitColumn(value: tonStr, unit: 'ton/ay'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── İlerleme çubuğu ─────────────────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (carbonTons / 4.0).clamp(0.0, 1.0),
                backgroundColor: const Color(0xFF1D1B2E),
                valueColor: AlwaysStoppedAnimation(
                  isGood ? AppColors.ecoGreen : AppColors.boycottRed,
                ),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 10),

            // ── AI yorumu (varsa) ───────────────────────────────────────
            if (aiSummary.isNotEmpty) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.auto_awesome_rounded,
                      size: 13, color: AppColors.onPrimaryMuted),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      aiSummary,
                      style: const TextStyle(
                        color: AppColors.onPrimaryMuted,
                        fontSize: 12,
                        height: 1.4,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],

            // ── Kayıt sayısı ────────────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.cloud_outlined,
                    size: 13, color: AppColors.onPrimaryMuted),
                const SizedBox(width: 5),
                Text(
                  isCurrentMonth
                      ? 'Bu ay analiz edilen harcamalar • ${analyzed.length} kayıt'
                      : 'Tüm analiz edilen harcamalar • ${analyzed.length} kayıt',
                  style: const TextStyle(
                      color: AppColors.onPrimaryMuted, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitColumn extends StatelessWidget {
  final String value;
  final String unit;
  const _UnitColumn({required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.surface,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1,
                letterSpacing: -1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unit,
            style: const TextStyle(
              color: AppColors.onPrimaryMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white12,
    );
  }
}
