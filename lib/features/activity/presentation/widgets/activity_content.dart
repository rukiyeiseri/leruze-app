import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/data/model/expense_model.dart';
import '../../../harcama/logic/expense_state.dart';
import 'dismissible_card.dart';
import 'empty_screen.dart';

class ActivityContent extends StatelessWidget {
  final ExpenseLoaded state;
  final bool filterBoycotted;
  const ActivityContent({super.key, required this.state, this.filterBoycotted = false});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final fmt = DateFormat('MMMM yyyy', 'tr_TR');

    final List<Expense> expenses;
    final String title;
    if (filterBoycotted) {
      expenses = state.expenses.where((e) => e.isBoycotted).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      title = 'Boykot Edilen Harcamalar';
    } else {
      expenses = state.expensesByMonth(now.year, now.month);
      title = 'Son Harcamalar';
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(title,
                      style: Theme.of(context).textTheme.headlineLarge),
                ),
                if (!filterBoycotted)
                  Text(
                    fmt.format(now).toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall,
                  )
                else
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.boycottRedLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${expenses.length} MARKA',
                      style: const TextStyle(
                        color: AppColors.boycottRed,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (expenses.isEmpty)
          const SliverFillRemaining(child: EmptyScreen())
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => DismissibleCard(expense: expenses[i]),
                childCount: expenses.length,
              ),
            ),
          ),
      ],
    );
  }
}
