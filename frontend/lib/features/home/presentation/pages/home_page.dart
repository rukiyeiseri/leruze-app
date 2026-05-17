import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../widgets/boycott_warning_section.dart';
import '../widgets/expense_chart.dart';
import '../widgets/carbon_banner.dart';
import '../widgets/recent_transactions_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ExpenseCubit, ExpenseState>(
          builder: (context, state) {
            if (state is! ExpenseLoaded) {
              return const Center(
                  child: CircularProgressIndicator(color: AppColors.sectionPanel));
            }
            return _HomeContent(state: state);
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final ExpenseLoaded state;
  const _HomeContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final boycottExpenses =
        state.expenses.where((e) => e.isBoycotted).toList();

    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: MainAppBar()),
        SliverToBoxAdapter(child: CarbonBanner(state: state)),
        SliverToBoxAdapter(child: ExpenseChart(state: state)),
        if (state.expenses.isNotEmpty) ...[
          SliverToBoxAdapter(child: RecentTransactionsCard(state: state)),
        ],
        if (boycottExpenses.isNotEmpty) ...[
          SliverToBoxAdapter(
              child: BoycottWarningSection(boycottExpenses: boycottExpenses)),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
