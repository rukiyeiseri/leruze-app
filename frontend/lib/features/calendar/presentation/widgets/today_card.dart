import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/data/model/expense_model.dart';

class TodayCard extends StatelessWidget {
  final List<Expense> expenses;
  const TodayCard({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayExpenses = expenses
        .where((e) => e.date.day == now.day && e.date.month == now.month)
        .toList();
    if (todayExpenses.isEmpty) return const SizedBox.shrink();

    final todayTotal = todayExpenses.fold(0.0, (s, e) => s + e.amount);
    final fmt = NumberFormat('#,##0.00', 'tr_TR');
    final dateFmt = DateFormat('d MMMM', 'tr_TR');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Bugün: ${dateFmt.format(now)}',
                    style: Theme.of(context).textTheme.titleMedium),
                Text('₺${fmt.format(todayTotal)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 17)),
              ],
            ),
            const SizedBox(height: 10),
            ...todayExpenses.take(3).map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _dotColor(e.category),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(e.category,
                          style: const TextStyle(
                              fontSize: 15, color: AppColors.secondary)),
                    ),
                    Text('₺${fmt.format(e.amount)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _dotColor(String category) {
    switch (category) {
      case 'Gıda & Market':
        return AppColors.ecoGreen;
      case 'Giyim':
      case 'Teknoloji':
        return AppColors.warningYellow;
      default:
        return AppColors.primary;
    }
  }
}

