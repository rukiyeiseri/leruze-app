import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/tr_date.dart';
import '../../data/model/goal_model.dart';

class GoalHeaderCard extends StatelessWidget {
  final Goal goal;
  final int elapsedMonths;
  const GoalHeaderCard({super.key, required this.goal, required this.elapsedMonths});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1740), Color(0xFF2D2A6E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  goal.goalCategory,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                TrDate.format(goal.createdAt),
                style: const TextStyle(fontSize: 12, color: Colors.white38),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            goal.goalName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              GoalHeaderStat(
                  label: 'Hedef Süre',
                  value: goal.durationText,
                  color: Colors.white70),
              const SizedBox(width: 20),
              GoalHeaderStat(
                  label: 'Aylık Tasarruf',
                  value: '${goal.monthlySavings.toStringAsFixed(0)} ₺',
                  color: Colors.white70),
              const SizedBox(width: 20),
              GoalHeaderStat(
                  label: 'Geçen Süre',
                  value: elapsedMonths == 0 ? 'Yeni' : '$elapsedMonths ay',
                  color: Colors.white70),
            ],
          ),
        ],
      ),
    );
  }
}

class GoalHeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const GoalHeaderStat(
      {super.key,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, color: Colors.white38)),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}
