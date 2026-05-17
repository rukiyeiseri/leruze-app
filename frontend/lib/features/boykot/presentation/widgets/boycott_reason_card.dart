import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class BoycottReasonCard extends StatelessWidget {
  final String reason;
  const BoycottReasonCard({super.key, required this.reason});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.boycottRed.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: AppColors.boycottRed, size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                'Boykot Nedeni',
                style: TextStyle(
                  color: AppColors.surface,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            reason,
            style: const TextStyle(
              color: Color(0xFFD4D2FF),
              fontSize: 14,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}
