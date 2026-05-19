import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class PastGoalsHeader extends StatelessWidget {
  final int count;
  final bool loading;
  const PastGoalsHeader({super.key, required this.count, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('Geçmiş Hedefler',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(width: 8),
        if (!loading && count > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
            ),
          ),
      ],
    );
  }
}
