import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/tr_date.dart';
import '../../data/model/goal_model.dart';

class GoalProfileComparisonCard extends StatelessWidget {
  final Goal goal;
  final int originalMonths;
  final double currentIncome;
  final double currentExpenses;
  final double currentSavings;
  final int updatedMonths;

  const GoalProfileComparisonCard({
    super.key,
    required this.goal,
    required this.originalMonths,
    required this.currentIncome,
    required this.currentExpenses,
    required this.currentSavings,
    required this.updatedMonths,
  });

  @override
  Widget build(BuildContext context) {
    final diff = updatedMonths - originalMonths;
    final faster = diff < 0;
    final noChange = diff == 0;
    final statusColor = noChange
        ? AppColors.hint
        : faster
            ? AppColors.ecoGreen
            : AppColors.boycottRed;
    final statusBg = noChange
        ? AppColors.background
        : faster
            ? AppColors.ecoGreenLight
            : AppColors.boycottRedLight;
    final statusText = noChange
        ? 'Plan değişmedi'
        : faster
            ? '${diff.abs()} ay daha erken tamamlanır'
            : '${diff.abs()} ay daha geç tamamlanır';
    final statusIcon = noChange
        ? Icons.remove_circle_outline
        : faster
            ? Icons.arrow_upward_rounded
            : Icons.arrow_downward_rounded;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Güncel Profile Göre',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
          const SizedBox(height: 4),
          const Text(
              'Profilinizdeki gelir/gider değişimlerine göre güncellendi',
              style: TextStyle(fontSize: 12, color: AppColors.secondary)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GoalCompareCol(
                  label: 'Orijinal Plan',
                  duration: goal.durationText,
                  savings: '${goal.monthlySavings.toStringAsFixed(0)} ₺/ay',
                  color: AppColors.accent,
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: AppColors.divider,
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: GoalCompareCol(
                  label: 'Güncel Tahmin',
                  duration: TrDate.monthsToText(updatedMonths),
                  savings: '${currentSavings.toStringAsFixed(0)} ₺/ay',
                  color: AppColors.ecoGreen,
                ),
              ),
            ],
          ),
          if (updatedMonths > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                  color: statusBg, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Icon(statusIcon, size: 16, color: statusColor),
                  const SizedBox(width: 8),
                  Text(statusText,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: statusColor)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GoalProfileRow(
                    icon: Icons.payments_outlined,
                    label: 'Aylık Gelir',
                    value: '${currentIncome.toStringAsFixed(0)} ₺'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GoalProfileRow(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Aylık Gider',
                    value: '${currentExpenses.toStringAsFixed(0)} ₺'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GoalCompareCol extends StatelessWidget {
  final String label;
  final String duration;
  final String savings;
  final Color color;
  const GoalCompareCol({
    super.key,
    required this.label,
    required this.duration,
    required this.savings,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.hint)),
        const SizedBox(height: 4),
        Text(duration,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        Text(savings,
            style: const TextStyle(
                fontSize: 12, color: AppColors.secondary)),
      ],
    );
  }
}

class GoalProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const GoalProfileRow(
      {super.key,
      required this.icon,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.hint),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 10, color: AppColors.hint)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }
}
