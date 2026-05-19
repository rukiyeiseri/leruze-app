import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class GoalAdviceCard extends StatelessWidget {
  final String advice;
  const GoalAdviceCard({super.key, required this.advice});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warningYellowLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.lightbulb_outline_rounded,
                size: 16, color: AppColors.warningYellow),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Tavsiyesi',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
                const SizedBox(height: 4),
                Text(advice,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondary,
                        height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
