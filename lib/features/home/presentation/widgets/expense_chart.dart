import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/logic/expense_state.dart';

class ExpenseChart extends StatefulWidget {
  final ExpenseLoaded state;
  const ExpenseChart({super.key, required this.state});

  @override
  State<ExpenseChart> createState() => _ExpenseChartState();
}

class _ExpenseChartState extends State<ExpenseChart> {
  int _touchedIndex = -1;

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
    final totals = widget.state.categoryTotals;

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
    final categories = totals.keys.toList();
    final fmt = NumberFormat('#,##0.00', 'tr_TR');

    final sections = categories.asMap().entries.map((entry) {
      final i = entry.key;
      final cat = entry.value;
      final isTouched = i == _touchedIndex;
      return PieChartSectionData(
        value: totals[cat]!,
        color: _colorFor(cat),
        radius: isTouched ? 52 : 42,
        showTitle: false,
      );
    }).toList();

    final touchedCategory = _touchedIndex >= 0 && _touchedIndex < categories.length
        ? categories[_touchedIndex]
        : null;
    final touchedValue = touchedCategory != null ? totals[touchedCategory]! : null;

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
            Text('Harcama Analizi',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (FlTouchEvent event, pieTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              _touchedIndex = -1;
                            } else {
                              _touchedIndex = pieTouchResponse
                                  .touchedSection!.touchedSectionIndex;
                            }
                          });
                        },
                      ),
                      sections: sections,
                      centerSpaceRadius: 64,
                      sectionsSpace: 3,
                    ),
                  ),
                  // Center label: shows touched category or total
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: touchedCategory != null
                        ? _TouchedLabel(
                            key: ValueKey(touchedCategory),
                            category: touchedCategory,
                            color: _colorFor(touchedCategory),
                            value: '₺${fmt.format(touchedValue!)}',
                          )
                        : _TotalLabel(
                            key: const ValueKey('total'),
                            total: '₺${fmt.format(total)}',
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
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

class _TotalLabel extends StatelessWidget {
  final String total;
  const _TotalLabel({super.key, required this.total});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('TOPLAM',
            style: TextStyle(
                fontSize: 10, color: AppColors.hint, letterSpacing: 1)),
        const SizedBox(height: 2),
        Text(total,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.primary)),
      ],
    );
  }
}

class _TouchedLabel extends StatelessWidget {
  final String category;
  final Color color;
  final String value;
  const _TouchedLabel(
      {super.key,
      required this.category,
      required this.color,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(category,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.3)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}
