import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/tr_date.dart';
import '../../../harcama/data/model/expense_model.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../widgets/calendar_header.dart';
import '../widgets/calendar_legend.dart';
import '../widgets/ecological_impact_banner.dart';
import '../widgets/monthly_calendar.dart';
import '../widgets/monthly_total_card.dart';
import '../widgets/today_card.dart';
import '../widgets/total_eco_card.dart';
import '../widgets/weekly_analysis.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _viewMonth = DateTime.now();

  void _showDaySheet(
      BuildContext context, DateTime day, List<Expense> expenses) {
    final fmt     = NumberFormat('#,##0', 'tr_TR');
    final total   = expenses.fold(0.0, (s, e) => s + e.amount);
    final dateStr = TrDate.formatFull(day);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: expenses.isEmpty ? 0.35 : 0.55,
        minChildSize: 0.25,
        maxChildSize: 0.85,
        builder: (_, scrollCtrl) => GestureDetector(
          onTap: () => Navigator.pop(sheetCtx),
          child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              const SizedBox(height: 12),
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(dateStr,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                    ),
                    if (expenses.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.accentLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '₺${fmt.format(total)}',
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              // List
              Expanded(
                child: expenses.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long_outlined,
                                size: 40, color: Colors.grey[300]),
                            const SizedBox(height: 10),
                            Text('Bu gün harcama yok',
                                style: TextStyle(
                                    color: Colors.grey[400], fontSize: 14)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        controller: scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        itemCount: expenses.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 16, indent: 52),
                        itemBuilder: (_, i) {
                          final e = expenses[i];
                          return Row(
                            children: [
                              // Avatar
                              Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  color: e.isBoycotted
                                      ? AppColors.boycottRedLight
                                      : AppColors.accentLight,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(e.initials,
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: e.isBoycotted
                                              ? AppColors.boycottRed
                                              : AppColors.accent)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Name + category
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(e.brandName,
                                              style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.primary)),
                                        ),
                                        if (e.isBoycotted)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.boycottRedLight,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text('Boykot',
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        AppColors.boycottRed)),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(e.category,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.secondary)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Amount
                              Text('₺${fmt.format(e.amount)}',
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary)),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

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
            final loaded = state is ExpenseLoaded ? state : null;
            final monthExpenses =
                loaded?.expensesByMonth(_viewMonth.year, _viewMonth.month) ??
                    <Expense>[];
            final monthTotal =
                monthExpenses.fold(0.0, (s, e) => s + e.amount);
            final analyzedExpenses =
                loaded?.analyzedExpenses.toList() ?? <Expense>[];

            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: MainAppBar()),
                SliverToBoxAdapter(
                    child: CalendarHeader(
                        viewMonth: _viewMonth,
                        onPrev: _prevMonth,
                        onNext: _nextMonth)),
                SliverToBoxAdapter(
                    child: MonthlyTotalCard(monthTotal: monthTotal)),
                SliverToBoxAdapter(child: TodayCard(expenses: monthExpenses)),
                SliverToBoxAdapter(
                    child: EcologicalImpactBanner(expenses: monthExpenses)),
                if (analyzedExpenses.isNotEmpty)
                  SliverToBoxAdapter(
                      child:
                          TotalEcoCard(analyzedExpenses: analyzedExpenses)),
                SliverToBoxAdapter(
                  child: MonthlyCalendar(
                    viewMonth: _viewMonth,
                    expenses: monthExpenses,
                    onDayTap: (day, dayExpenses) =>
                        _showDaySheet(context, day, dayExpenses),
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
