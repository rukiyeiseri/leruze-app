import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';

class MonthlyTotalCard extends StatelessWidget {
  final double monthTotal;
  const MonthlyTotalCard({super.key, required this.monthTotal});

  static const double _budget = 17000.0;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00', 'tr_TR');
    final percent = ((monthTotal / _budget) * 100).clamp(0, 100);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Aylık Toplam Harcama',
                style: TextStyle(color: AppColors.secondary, fontSize: 15)),
            const SizedBox(height: 8),
            Text('₺${fmt.format(monthTotal)}',
                style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Bütçe Durumu',
                    style:
                        TextStyle(color: AppColors.secondary, fontSize: 15)),
                Text('${percent.toStringAsFixed(0)}% Kullanıldı',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent / 100,
                backgroundColor: AppColors.divider,
                valueColor: AlwaysStoppedAnimation(
                  percent > 80
                      ? AppColors.boycottRed
                      : AppColors.warningYellow,
                ),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

