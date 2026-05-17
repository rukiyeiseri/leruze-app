import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../activity/presentation/pages/activity_page.dart';
import '../../../harcama/logic/expense_state.dart';

class RecentTransactionsCard extends StatelessWidget {
  final ExpenseLoaded state;
  const RecentTransactionsCard({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final recent = state.expenses.take(3).toList();
    final fmt = NumberFormat('#,##0.00', 'tr_TR');
    final dateFmt = DateFormat('d MMMM, HH:mm', 'tr_TR');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Son İşlemler',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            ...recent.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(e.brandName.isNotEmpty
                            ? e.brandName[0].toUpperCase()
                            : '?'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.brandName,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text(dateFmt.format(e.date),
                              style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('₺${fmt.format(e.amount)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        if (e.isBoycotted)
                          const Text('Boykot',
                              style: TextStyle(
                                  fontSize: 11, color: AppColors.boycottRed)),
                      ],
                    ),
                  ],
                ),
              );
            }),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActivityPage()),
              ),
              child: const Text(
                'Tümünü Gör →',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
