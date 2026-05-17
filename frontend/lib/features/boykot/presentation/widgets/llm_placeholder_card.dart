import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class LLMPlaceholderCard extends StatelessWidget {
  final String category;
  const LLMPlaceholderCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.ecoGreenLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.ecoGreen, size: 16),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Alternatif Önerileri',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary),
                    ),
                    Text(
                      'Yakında • LLM entegrasyonu',
                      style: TextStyle(fontSize: 11, color: AppColors.hint),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warningYellowLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'YAKINDA',
                  style: TextStyle(
                    color: AppColors.warningYellow,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded,
                    size: 18, color: AppColors.hint),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '"$category" kategorisi için etik ve yerli alternatifler yapay zeka tarafından önerilecek.',
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondary,
                        height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
