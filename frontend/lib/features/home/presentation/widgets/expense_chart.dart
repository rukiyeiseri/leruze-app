import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/logic/expense_state.dart';

class ExpenseChart extends StatelessWidget {
  final ExpenseLoaded state;
  const ExpenseChart({super.key, required this.state});

  static const _catColors = {
    'Giyim': AppColors.catGiyim,
    'Teknoloji': AppColors.catTeknoloji,
    'Enerji': AppColors.catEnerji,
    'Gıda & Market': AppColors.catGida,
    'Ulaşım': AppColors.catUlasim,
  };

  Color _colorFor(String cat) => _catColors[cat] ?? AppColors.catDiger;

  @override
  Widget build(BuildContext context) {
    final totals = state.categoryTotals;

    if (totals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Harcama Analizi',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 48),
              const Center(
                child: Text(
                  'Henüz harcama yok',
                  style: TextStyle(color: AppColors.hint),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      );
    }

    final total = totals.values.fold(0.0, (s, v) => s + v);
    final sections = totals.entries.map((e) {
      return PieChartSectionData(
        value: e.value,
        color: _colorFor(e.key),
        radius: 42,
        showTitle: false,
      );
    }).toList();

    final fmt = NumberFormat('#,##0.00', 'tr_TR');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Harcama Analizi',
                    style: Theme.of(context).textTheme.headlineMedium),
                const Text(
                  'DETAYLAR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 64,
                      sectionsSpace: 3,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('TOPLAM',
                          style: TextStyle(
                              fontSize: 10,
                              color: AppColors.hint,
                              letterSpacing: 1)),
                      const SizedBox(height: 2),
                      Text('₺${fmt.format(total)}',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 16),
            Wrap(
              spacing: 24,
              runSpacing: 8,
              children: totals.entries.map((e) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: _colorFor(e.key),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(e.key,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.secondary)),
                    const SizedBox(width: 6),
                    Text('₺${fmt.format(e.value)}',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
