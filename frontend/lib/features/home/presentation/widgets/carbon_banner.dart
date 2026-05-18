import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/logic/expense_state.dart';

class CarbonBanner extends StatelessWidget {
  final ExpenseLoaded state;
  const CarbonBanner({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final carbonTons = state.analyzedExpenses
            .fold(0.0, (s, e) => s + e.analysis!.carbonKg) /
        1000;
    final isGood = carbonTons < 2.0;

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
                    color: isGood
                        ? AppColors.ecoGreen.withValues(alpha: 0.25)
                        : AppColors.boycottRed.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isGood
                            ? Icons.check_circle_outline_rounded
                            : Icons.warning_amber_rounded,
                        size: 13,
                        color: isGood
                            ? AppColors.ecoGreen
                            : AppColors.boycottRed,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isGood ? 'İyi Durumda' : 'Dikkat',
                        style: TextStyle(
                          color: isGood
                              ? AppColors.ecoGreen
                              : AppColors.boycottRed,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              carbonTons.toStringAsFixed(2),
              style: const TextStyle(
                color: AppColors.surface,
                fontSize: 48,
                fontWeight: FontWeight.w800,
                height: 1,
                letterSpacing: -2,
              ),
            ),
            const Text(
              'ton/ay',
              style: TextStyle(color: AppColors.onPrimaryMuted, fontSize: 15),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 8),
            const Text(
              'Geçen aya göre güncel takip',
              style: TextStyle(color: AppColors.onPrimaryMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
