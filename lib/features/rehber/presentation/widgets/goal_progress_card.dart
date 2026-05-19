import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/price_formatter.dart';

class GoalProgressCard extends StatelessWidget {
  final double progress;
  final int elapsed;
  final int total;
  final double accumulated;
  final double estimatedPrice;
  // If provided, overrides the time-based (total - elapsed) remaining display.
  final int? remainingMonths;

  const GoalProgressCard({
    super.key,
    required this.progress,
    required this.elapsed,
    required this.total,
    required this.accumulated,
    required this.estimatedPrice,
    this.remainingMonths,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = (remainingMonths ?? (total - elapsed)).clamp(0, 9999);
    final pct = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('İlerleme',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
              const Spacer(),
              Text('%$pct',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.accentLight,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GoalProgressStat(
                  icon: Icons.savings_outlined,
                  label: 'Biriktirilen (tahmini)',
                  value: PriceFormatter.compact(accumulated),
                  color: AppColors.ecoGreen,
                  bg: AppColors.ecoGreenLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GoalProgressStat(
                  icon: Icons.hourglass_bottom_rounded,
                  label: 'Kalan Süre',
                  value: remaining == 0 ? 'Tamamlandı!' : '$remaining ay',
                  color: remaining == 0 ? AppColors.ecoGreen : AppColors.accent,
                  bg: remaining == 0 ? AppColors.ecoGreenLight : AppColors.accentLight,
                ),
              ),
            ],
          ),
          if (estimatedPrice > 0) ...[
            const SizedBox(height: 10),
            GoalProgressStat(
              icon: Icons.flag_outlined,
              label: 'Hedef Tutar',
              value: PriceFormatter.compact(estimatedPrice),
              color: AppColors.primary,
              bg: AppColors.background,
            ),
          ],
        ],
      ),
    );
  }
}

class GoalProgressStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color bg;
  const GoalProgressStat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.secondary)),
                Text(value,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
