import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../harcama/data/model/expense_model.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../widgets/calendar_header.dart';
import '../widgets/calendar_legend.dart';
import '../widgets/ecological_impact_banner.dart';
import '../widgets/monthly_calendar.dart';
import '../widgets/monthly_total_card.dart';
import '../widgets/today_card.dart';
import '../widgets/weekly_analysis.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _viewMonth = DateTime.now();

  void _prevMonth() => setState(() {
        _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1);
      });

  void _nextMonth() {
    final now = DateTime.now();
    final next = DateTime(_viewMonth.year, _viewMonth.month + 1);
    if (next.isAfter(DateTime(now.year, now.month))) return;
    setState(() => _viewMonth = next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ExpenseCubit, ExpenseState>(
          builder: (context, state) {
            final monthExpenses = state is ExpenseLoaded
                ? state.expensesByMonth(_viewMonth.year, _viewMonth.month)
                : <Expense>[];
            final monthTotal = monthExpenses.fold(0.0, (s, e) => s + e.amount);

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                    child: CalendarHeader(
                        viewMonth: _viewMonth,
                        onPrev: _prevMonth,
                        onNext: _nextMonth)),
                SliverToBoxAdapter(
                    child: MonthlyTotalCard(monthTotal: monthTotal)),
                SliverToBoxAdapter(
                    child: TodayCard(expenses: monthExpenses)),
                const SliverToBoxAdapter(child: EcologicalImpactBanner()),
                SliverToBoxAdapter(
                  child: MonthlyCalendar(
                    viewMonth: _viewMonth,
                    expenses: monthExpenses,
                  ),
                ),
                const SliverToBoxAdapter(child: CalendarLegend()),
                SliverToBoxAdapter(
                    child: WeeklyAnalysis(expenses: monthExpenses)),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
    );
  }
}
