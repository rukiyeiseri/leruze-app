import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../data/model/goal_model.dart';

class GoalChartCard extends StatelessWidget {
  final Goal goal;
  final int originalMonths;
  final int elapsedMonths;
  final double? currentSavings;
  final int? updatedMonths;

  const GoalChartCard({
    super.key,
    required this.goal,
    required this.originalMonths,
    required this.elapsedMonths,
    this.currentSavings,
    this.updatedMonths,
  });

  int get _maxMonths {
    int max = originalMonths;
    if (updatedMonths != null && updatedMonths! > max) max = updatedMonths!;
    if (elapsedMonths > max) max = elapsedMonths;
    return (max + 2).clamp(6, 120);
  }

  static List<FlSpot> _buildSpots(
      double savings, int totalMonths, double goalPrice) {
    final spots = <FlSpot>[];
    for (int i = 0; i <= totalMonths; i++) {
      final y = (i * savings).clamp(0.0, goalPrice);
      spots.add(FlSpot(i.toDouble(), y));
      if (y >= goalPrice) break;
    }
    return spots;
  }

  static double _xInterval(double total) {
    if (total <= 12) return 2;
    if (total <= 24) return 4;
    if (total <= 48) return 6;
    return 12;
  }

  static double _yInterval(double maxY) {
    if (maxY <= 5000) return 1000;
    if (maxY <= 20000) return 5000;
    if (maxY <= 100000) return 20000;
    if (maxY <= 500000) return 100000;
    if (maxY <= 2000000) return 500000;
    return 1000000;
  }

  @override
  Widget build(BuildContext context) {
    final goalPrice = goal.estimatedPrice;
    final totalX   = _maxMonths.toDouble();
    final maxY     = goalPrice * 1.15;

    final originalSpots = _buildSpots(goal.monthlySavings, _maxMonths, goalPrice);
    final updatedSpots  = (currentSavings != null && currentSavings! > 0)
        ? _buildSpots(currentSavings!, _maxMonths, goalPrice)
        : <FlSpot>[];
    final elapsedX = elapsedMonths.toDouble().clamp(0.0, totalX);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tasarruf Grafiği',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
          const SizedBox(height: 6),
          const Text('Hedefe ulaşana kadar aylık birikim',
              style: TextStyle(fontSize: 12, color: AppColors.secondary)),
          const SizedBox(height: 16),
          Row(
            children: [
              const GoalChartLegend(
                  color: AppColors.accent, label: 'Orijinal plan'),
              if (updatedSpots.isNotEmpty) ...[
                const SizedBox(width: 16),
                const GoalChartLegend(
                    color: AppColors.ecoGreen, label: 'Güncel profil'),
              ],
              const SizedBox(width: 16),
              const GoalChartLegend(
                  color: AppColors.boycottRed, label: 'Hedef', isDashed: true),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: totalX,
                minY: 0,
                maxY: maxY,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _yInterval(maxY),
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: AppColors.divider,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 52,
                      interval: _yInterval(maxY),
                      getTitlesWidget: (v, meta) {
                        if (v == 0 || v > maxY) return const SizedBox.shrink();
                        return Text(
                          PriceFormatter.compactLabel(v),
                          style: const TextStyle(
                              fontSize: 10, color: AppColors.hint),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: _xInterval(totalX),
                      getTitlesWidget: (v, meta) {
                        if (v == 0) return const SizedBox.shrink();
                        return Text(
                          '${v.toInt()}a',
                          style: const TextStyle(
                              fontSize: 10, color: AppColors.hint),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: goalPrice,
                      color: AppColors.boycottRed,
                      strokeWidth: 1.5,
                      dashArray: [6, 4],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        labelResolver: (_) => '  Hedef',
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.boycottRed,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                  verticalLines: elapsedX > 0
                      ? [
                          VerticalLine(
                            x: elapsedX,
                            color: AppColors.hint,
                            strokeWidth: 1,
                            dashArray: [4, 3],
                            label: VerticalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              labelResolver: (_) => ' Bugün',
                              style: const TextStyle(
                                  fontSize: 10, color: AppColors.hint),
                            ),
                          ),
                        ]
                      : [],
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: originalSpots,
                    isCurved: true,
                    color: AppColors.accent,
                    barWidth: 2.5,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.accent.withValues(alpha: 0.08),
                    ),
                  ),
                  if (updatedSpots.isNotEmpty)
                    LineChartBarData(
                      spots: updatedSpots,
                      isCurved: true,
                      color: AppColors.ecoGreen,
                      barWidth: 2.5,
                      dashArray: [6, 3],
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.ecoGreen.withValues(alpha: 0.06),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GoalChartLegend extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDashed;
  const GoalChartLegend(
      {super.key,
      required this.color,
      required this.label,
      this.isDashed = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 2.5,
          decoration: isDashed
              ? null
              : BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(2)),
          child: isDashed
              ? CustomPaint(painter: _DashedLinePainter(color))
              : null,
        ),
        const SizedBox(width: 5),
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: AppColors.secondary)),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  const _DashedLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
          Offset(x, size.height / 2), Offset(x + 4, size.height / 2), paint);
      x += 8;
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
