import 'package:flutter/material.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../harcama/logic/expense_state.dart';
import 'boycott_warning_section.dart';
import 'carbon_banner.dart';
import 'expense_chart.dart';
import 'recent_transactions_card.dart';

class HomeContent extends StatelessWidget {
  final ExpenseLoaded state;
  const HomeContent({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final boycottExpenses = state.expenses.where((e) => e.isBoycotted).toList();

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: MainAppBar()),
        SliverToBoxAdapter(child: CarbonBanner(state: state)),
        SliverToBoxAdapter(child: ExpenseChart(state: state)),
        if (state.expenses.isNotEmpty)
          SliverToBoxAdapter(child: RecentTransactionsCard(state: state)),
        if (boycottExpenses.isNotEmpty)
          SliverToBoxAdapter(
              child: BoycottWarningSection(boycottExpenses: boycottExpenses)),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
