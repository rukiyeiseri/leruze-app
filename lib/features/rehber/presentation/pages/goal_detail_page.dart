import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../../../profile/data/profile_service.dart';
import '../../data/model/goal_model.dart';
import '../widgets/goal_header_card.dart';
import '../widgets/goal_progress_card.dart';
import '../widgets/goal_chart_card.dart';
import '../widgets/goal_profile_comparison_card.dart';
import '../widgets/goal_advice_card.dart';
import '../widgets/goal_tips_card.dart';

class GoalDetailPage extends StatefulWidget {
  final Goal goal;
  const GoalDetailPage({super.key, required this.goal});

  @override
  State<GoalDetailPage> createState() => _GoalDetailPageState();
}

class _GoalDetailPageState extends State<GoalDetailPage> {
  double _currentIncome   = 0;
  double _profileExpenses = 0; // ortalamaHarcama from profile (fallback)
  bool   _profileLoaded   = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await ProfileService.getProfile();
    if (data == null || !mounted) return;
    setState(() {
      _currentIncome   = (data['aylikGelir']     as num?)?.toDouble() ?? 0;
      _profileExpenses = (data['ortalamaHarcama'] as num?)?.toDouble() ?? 0;
      _profileLoaded   = true;
    });
  }

  int get _elapsedMonths {
    final days = DateTime.now().difference(widget.goal.createdAt).inDays;
    return (days / 30).floor().clamp(0, 9999);
  }

  int get _originalMonths => _parseDurationToMonths(widget.goal.durationText);

  static int _parseDurationToMonths(String text) {
    int months = 0;
    final y = RegExp(r'(\d+)\s*yıl').firstMatch(text);
    final m = RegExp(r'(\d+)\s*ay').firstMatch(text);
    if (y != null) months += int.parse(y.group(1)!) * 12;
    if (m != null) months += int.parse(m.group(1)!);
    return months;
  }

  /// Actual monthly expenses: use ExpenseCubit's tracked data when available,
  /// otherwise fall back to the profile's self-reported average.
  double _resolveMonthlyExpenses(double trackedExpenses) {
    if (trackedExpenses > 0) return trackedExpenses;
    return _profileExpenses;
  }

  @override
  Widget build(BuildContext context) {
    // Actual expense data from the tracker
    final expState = context.watch<ExpenseCubit>().state;
    final trackedExpenses = expState is ExpenseLoaded
        ? expState.currentMonthTotal
        : 0.0;

    // Effective monthly expenses: tracked > 0 → use it, else profile average
    final effectiveExpenses =
        _profileLoaded ? _resolveMonthlyExpenses(trackedExpenses) : _profileExpenses;

    // Monthly savings based on actual spending data
    final actualSavings = _profileLoaded
        ? (_currentIncome - effectiveExpenses).clamp(0.0, double.infinity)
        : widget.goal.monthlySavings;

    // How much has been accumulated (elapsed months × actual savings rate)
    final accumulated = _elapsedMonths * actualSavings;

    // Progress is money-based: accumulated / goal price
    final progress = widget.goal.estimatedPrice > 0
        ? (accumulated / widget.goal.estimatedPrice).clamp(0.0, 1.0)
        : 0.0;

    // How many more months remain at current savings rate
    final moneyLeft = (widget.goal.estimatedPrice - accumulated).clamp(0.0, double.infinity);
    final remainingMonths = (actualSavings > 0 && widget.goal.estimatedPrice > 0)
        ? (moneyLeft / actualSavings).ceil()
        : (_originalMonths - _elapsedMonths).clamp(0, 9999);

    // Updated total months at current rate (for comparison card)
    final updatedMonths = actualSavings > 0 && widget.goal.estimatedPrice > 0
        ? (widget.goal.estimatedPrice / actualSavings).ceil()
        : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GoalHeaderCard(goal: widget.goal, elapsedMonths: _elapsedMonths),
          const SizedBox(height: 14),
          GoalProgressCard(
            progress:        progress,
            elapsed:         _elapsedMonths,
            total:           _originalMonths,
            accumulated:     accumulated,
            estimatedPrice:  widget.goal.estimatedPrice,
            remainingMonths: remainingMonths,
          ),
          const SizedBox(height: 14),
          if (widget.goal.estimatedPrice > 0) ...[
            GoalChartCard(
              goal:           widget.goal,
              originalMonths: _originalMonths,
              elapsedMonths:  _elapsedMonths,
              currentSavings: _profileLoaded ? actualSavings : null,
              updatedMonths:  _profileLoaded ? updatedMonths  : null,
            ),
            const SizedBox(height: 14),
          ],
          if (_profileLoaded) ...[
            GoalProfileComparisonCard(
              goal:            widget.goal,
              originalMonths:  _originalMonths,
              currentIncome:   _currentIncome,
              currentExpenses: effectiveExpenses,
              currentSavings:  actualSavings,
              updatedMonths:   updatedMonths,
            ),
            const SizedBox(height: 14),
          ],
          if (widget.goal.mainAdvice.isNotEmpty) ...[
            GoalAdviceCard(advice: widget.goal.mainAdvice),
            const SizedBox(height: 14),
          ],
          if (widget.goal.tips.isNotEmpty)
            GoalTipsCard(tips: widget.goal.tips),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
