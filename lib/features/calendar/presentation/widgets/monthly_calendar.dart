import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/data/model/expense_model.dart';

class MonthlyCalendar extends StatelessWidget {
  final DateTime viewMonth;
  final List<Expense> expenses;
  final void Function(DateTime day, List<Expense> dayExpenses)? onDayTap;

  const MonthlyCalendar({
    super.key,
    required this.viewMonth,
    required this.expenses,
    this.onDayTap,
  });

  Map<int, List<Expense>> get _byDay {
    final map = <int, List<Expense>>{};
    for (final e in expenses) {
      map[e.date.day] = [...(map[e.date.day] ?? []), e];
    }
    return map;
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

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(viewMonth.year, viewMonth.month, 1);
    final daysInMonth =
        DateTime(viewMonth.year, viewMonth.month + 1, 0).day;
    final startOffset = (firstDay.weekday - 1) % 7;
    final byDay = _byDay;
    final today = DateTime.now();
    final isCurrentMonth =
        viewMonth.year == today.year && viewMonth.month == today.month;

    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              children: days
                  .map((d) => Expanded(
                        child: Center(
                          child: Text(d,
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.secondary)),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 0.85,
              ),
              itemCount: startOffset + daysInMonth,
              itemBuilder: (_, i) {
                if (i < startOffset) return const SizedBox.shrink();
                final day = i - startOffset + 1;
                final isToday = isCurrentMonth && day == today.day;
                final dayExpenses = byDay[day] ?? [];
                final fmt = NumberFormat('#,##0', 'tr_TR');
                final dayTotal =
                    dayExpenses.fold(0.0, (s, e) => s + e.amount);

                return GestureDetector(
                  onTap: onDayTap == null
                      ? null
                      : () => onDayTap!(
                            DateTime(viewMonth.year, viewMonth.month, day),
                            dayExpenses,
                          ),
                  child: Container(
                  decoration: BoxDecoration(
                    color: isToday ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isToday
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: isToday
                              ? AppColors.surface
                              : AppColors.primary,
                        ),
                      ),
                      if (dayExpenses.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: dayExpenses
                              .take(2)
                              .map((e) => Container(
                                    width: 5,
                                    height: 5,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 1),
                                    decoration: BoxDecoration(
                                      color: isToday
                                          ? Colors.white70
                                          : _dotColor(e.category),
                                      shape: BoxShape.circle,
                                    ),
                                  ))
                              .toList(),
                        ),
                        if (isToday && dayTotal > 0) ...[
                          const SizedBox(height: 1),
                          Text(
                            '₺${fmt.format(dayTotal)}',
                            style: const TextStyle(
                                fontSize: 8, color: Colors.white70),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
