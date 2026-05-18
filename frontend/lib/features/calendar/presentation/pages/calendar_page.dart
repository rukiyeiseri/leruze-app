import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/sustainability_calc.dart';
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
            final loaded = state is ExpenseLoaded ? state : null;
            final monthExpenses =
                loaded?.expensesByMonth(_viewMonth.year, _viewMonth.month) ??
                    <Expense>[];
            final monthTotal = monthExpenses.fold(0.0, (s, e) => s + e.amount);
            final analyzedExpenses =
                loaded?.analyzedExpenses.toList() ?? <Expense>[];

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
                SliverToBoxAdapter(
                    child: EcologicalImpactBanner(expenses: monthExpenses)),
                if (analyzedExpenses.isNotEmpty)
                  SliverToBoxAdapter(
                      child: _TotalEcoCard(analyzedExpenses: analyzedExpenses)),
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

// ── All-time AI ecological totals card ─────────────────────────────────────────

class _TotalEcoCard extends StatelessWidget {
  final List<Expense> analyzedExpenses;
  const _TotalEcoCard({required this.analyzedExpenses});

  @override
  Widget build(BuildContext context) {
    final totalCarbon =
        analyzedExpenses.fold(0.0, (s, e) => s + e.analysis!.carbonKg);
    final totalWater =
        analyzedExpenses.fold(0.0, (s, e) => s + e.analysis!.waterLitres);
    final totalLand =
        analyzedExpenses.fold(0.0, (s, e) => s + e.analysis!.landM2);
    final count = analyzedExpenses.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.public_rounded,
                      size: 16, color: AppColors.accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Toplam Ekolojik Etki',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        '$count harcama AI ile analiz edildi',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.secondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _EcoTotalBox(
                  emoji: '💨',
                  label: 'Toplam Karbon',
                  value: SustainabilityCalc.formatCarbon(totalCarbon),
                ),
                const SizedBox(width: 8),
                _EcoTotalBox(
                  emoji: '💧',
                  label: 'Toplam Su',
                  value: SustainabilityCalc.formatWater(totalWater),
                ),
                const SizedBox(width: 8),
                _EcoTotalBox(
                  emoji: '🌱',
                  label: 'Toplam Arazi',
                  value: SustainabilityCalc.formatLand(totalLand),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EcoTotalBox extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;

  const _EcoTotalBox({
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$emoji  $label',
              style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.hint,
                  fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
