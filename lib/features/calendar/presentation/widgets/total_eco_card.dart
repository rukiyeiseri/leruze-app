import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/sustainability_calc.dart';
import '../../../harcama/data/model/expense_model.dart';

class TotalEcoCard extends StatelessWidget {
  final List<Expense> analyzedExpenses;
  const TotalEcoCard({super.key, required this.analyzedExpenses});

  @override
  Widget build(BuildContext context) {
    final totalCarbon =
        analyzedExpenses.fold(0.0, (s, e) => s + e.analysis!.carbonKg);
    final totalWater =
        analyzedExpenses.fold(0.0, (s, e) => s + e.analysis!.waterLitres);
    final totalLand =
        analyzedExpenses.fold(0.0, (s, e) => s + e.analysis!.landM2);
    final count = analyzedExpenses.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.public_rounded,
                      size: 16, color: AppColors.accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Toplam Ekolojik Etki',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        '$count harcama AI ile analiz edildi',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.secondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                EcoTotalBox(
                  emoji: '💨',
                  label: 'Toplam Karbon',
                  value: SustainabilityCalc.formatCarbon(totalCarbon),
                ),
                const SizedBox(width: 8),
                EcoTotalBox(
                  emoji: '💧',
                  label: 'Toplam Su',
                  value: SustainabilityCalc.formatWater(totalWater),
                ),
                const SizedBox(width: 8),
                EcoTotalBox(
                  emoji: '🌱',
                  label: 'Toplam Arazi',
                  value: SustainabilityCalc.formatLand(totalLand),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class EcoTotalBox extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;

  const EcoTotalBox({
    super.key,
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$emoji  $label',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.hint,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
