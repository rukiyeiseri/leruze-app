import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../../../add_expense/presentation/pages/add_expense_page.dart';
import '../widgets/dismissible_card.dart';
import '../widgets/empty_screen.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpensePage()),
        ),
        backgroundColor: AppColors.sectionAktivite,
        foregroundColor: AppColors.primary,
        elevation: 0,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Harcama Ekle',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: BlocBuilder<ExpenseCubit, ExpenseState>(
          builder: (context, state) {
            if (state is! ExpenseLoaded) {
              return const Center(
                  child: CircularProgressIndicator(color: AppColors.sectionAktivite));
            }
            return _ActivityContent(state: state);
          },
        ),
      ),
    );
  }
}

class _ActivityContent extends StatelessWidget {
  final ExpenseLoaded state;
  const _ActivityContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final fmt = DateFormat('MMMM yyyy', 'tr_TR');
    final monthlyExpenses = state.expensesByMonth(now.year, now.month);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text('Son Harcamalar',
                      style: Theme.of(context).textTheme.headlineLarge),
                ),
                Text(
                  fmt.format(now).toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
        if (monthlyExpenses.isEmpty)
          const SliverFillRemaining(child: EmptyScreen())
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => DismissibleCard(expense: monthlyExpenses[i]),
                childCount: monthlyExpenses.length,
              ),
            ),
          ),
      ],
    );
  }
}
