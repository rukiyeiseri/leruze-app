import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/data/model/expense_model.dart';

class WeeklyAnalysis extends StatelessWidget {
  final List<Expense> expenses;
  const WeeklyAnalysis({super.key, required this.expenses});

  static const double _maxBarH = 80;
  static const double _labelZoneH = 22;
  static const double _gap1 = 4;
  static const double _gap2 = 8;
  static const double _footerH = 18;
  static const double _totalH =
      _labelZoneH + _gap1 + _maxBarH + _gap2 + _footerH;

  List<double> get _weeklyTotals {
    final weekly = [0.0, 0.0, 0.0, 0.0];
    for (final e in expenses) {
      final week = ((e.date.day - 1) / 7).floor().clamp(0, 3);
      weekly[week] += e.amount;
    }
    return weekly;
  }

  Color _barColor(double value, double maxVal) {
    if (value == 0 || maxVal == 0) return AppColors.divider;
    final ratio = value / maxVal;
    if (ratio >= 0.75) return AppColors.boycottRed;
    if (ratio >= 0.4) return AppColors.warningYellow;
    return AppColors.ecoGreen;
  }

  @override
  Widget build(BuildContext context) {
    final totals = _weeklyTotals;
    final maxVal = totals.reduce((a, b) => a > b ? a : b);
    final fmt = NumberFormat('#,##0', 'tr_TR');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Haftalık Analiz',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            SizedBox(
              height: _totalH,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(4, (i) {
                  final value = totals[i];
                  final ratio = maxVal > 0 ? value / maxVal : 0.0;
                  final barH = value == 0
                      ? 4.0
                      : (ratio * _maxBarH).clamp(8.0, _maxBarH);
                  final color = _barColor(value, maxVal);

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: _labelZoneH,
                            child: value > 0
                                ? Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Text(
                                      '₺${fmt.format(value)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: color,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          const SizedBox(height: _gap1),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOut,
                            height: barH,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: _gap2),
                          SizedBox(
                            height: _footerH,
                            child: Center(
                              child: Text(
                                '${i + 1}. Hf',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                _BarLegendDot(color: AppColors.ecoGreen, label: 'Düşük'),
                SizedBox(width: 16),
                _BarLegendDot(color: AppColors.warningYellow, label: 'Orta'),
                SizedBox(width: 16),
                _BarLegendDot(color: AppColors.boycottRed, label: 'Yüksek'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BarLegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _BarLegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label,
            style:
                const TextStyle(fontSize: 13, color: AppColors.secondary)),
      ],
    );
  }
}

