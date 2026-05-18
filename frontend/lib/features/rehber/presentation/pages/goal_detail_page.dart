import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../profile/data/profile_service.dart';
import '../../data/model/goal_model.dart';

class GoalDetailPage extends StatefulWidget {
  final Goal goal;
  const GoalDetailPage({super.key, required this.goal});

  @override
  State<GoalDetailPage> createState() => _GoalDetailPageState();
}

class _GoalDetailPageState extends State<GoalDetailPage> {
  double _currentIncome   = 0;
  double _currentExpenses = 0;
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
      _currentIncome   = (data['aylikGelir']      as num?)?.toDouble() ?? 0;
      _currentExpenses = (data['ortalamaHarcama']  as num?)?.toDouble() ?? 0;
      _profileLoaded   = true;
    });
  }


  int get _elapsedMonths {
    final days = DateTime.now().difference(widget.goal.createdAt).inDays;
    return (days / 30).floor().clamp(0, 9999);
  }

  int get _originalMonths => _parseDurationToMonths(widget.goal.durationText);

  double get _currentSavings =>
      (_currentIncome - _currentExpenses).clamp(0, double.infinity);

  int get _updatedMonths {
    if (_currentSavings <= 0 || widget.goal.estimatedPrice <= 0) return 0;
    return (widget.goal.estimatedPrice / _currentSavings).ceil();
  }

  double get _progress {
    final total = _originalMonths;
    if (total <= 0) return 0;
    return (_elapsedMonths / total).clamp(0.0, 1.0);
  }

  double get _accumulated => _elapsedMonths * widget.goal.monthlySavings;

  static int _parseDurationToMonths(String text) {
    int months = 0;
    final y = RegExp(r'(\d+)\s*yıl').firstMatch(text);
    final m = RegExp(r'(\d+)\s*ay').firstMatch(text);
    if (y != null) months += int.parse(y.group(1)!) * 12;
    if (m != null) months += int.parse(m.group(1)!);
    return months;
  }


  @override
  Widget build(BuildContext context) {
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
          _HeaderCard(goal: widget.goal, elapsedMonths: _elapsedMonths),
          const SizedBox(height: 14),
          _ProgressCard(
            progress:     _progress,
            elapsed:      _elapsedMonths,
            total:        _originalMonths,
            accumulated:  _accumulated,
            estimatedPrice: widget.goal.estimatedPrice,
          ),
          const SizedBox(height: 14),
          if (widget.goal.estimatedPrice > 0) ...[
            _ChartCard(
              goal:            widget.goal,
              originalMonths:  _originalMonths,
              elapsedMonths:   _elapsedMonths,
              currentSavings:  _profileLoaded ? _currentSavings : null,
              updatedMonths:   _profileLoaded ? _updatedMonths  : null,
            ),
            const SizedBox(height: 14),
          ],
          if (_profileLoaded) ...[
            _ProfileComparisonCard(
              goal:            widget.goal,
              originalMonths:  _originalMonths,
              currentIncome:   _currentIncome,
              currentExpenses: _currentExpenses,
              currentSavings:  _currentSavings,
              updatedMonths:   _updatedMonths,
            ),
            const SizedBox(height: 14),
          ],
          if (widget.goal.mainAdvice.isNotEmpty) ...[
            _AdviceCard(advice: widget.goal.mainAdvice),
            const SizedBox(height: 14),
          ],
          if (widget.goal.tips.isNotEmpty)
            _TipsCard(tips: widget.goal.tips),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _HeaderCard extends StatelessWidget {
  final Goal goal;
  final int elapsedMonths;
  const _HeaderCard({required this.goal, required this.elapsedMonths});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1740), Color(0xFF2D2A6E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(goal.goalCategory,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent)),
              ),
              const Spacer(),
              Text(
                _formatDate(goal.createdAt),
                style: const TextStyle(fontSize: 12, color: Colors.white38),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(goal.goalName,
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5)),
          const SizedBox(height: 8),
          Row(
            children: [
              _HeaderStat(
                  label: 'Hedef Süre',
                  value: goal.durationText,
                  color: Colors.white70),
              const SizedBox(width: 20),
              _HeaderStat(
                  label: 'Aylık Tasarruf',
                  value: '${goal.monthlySavings.toStringAsFixed(0)} ₺',
                  color: Colors.white70),
              const SizedBox(width: 20),
              _HeaderStat(
                  label: 'Geçen Süre',
                  value: elapsedMonths == 0
                      ? 'Yeni'
                      : '$elapsedMonths ay',
                  color: Colors.white70),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime dt) {
    const months = [
      '', 'Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz',
      'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'
    ];
    return '${dt.day} ${months[dt.month]} ${dt.year}';
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _HeaderStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, color: Colors.white38)),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

// ── İlerleme ──────────────────────────────────────────────────────────────────

class _ProgressCard extends StatelessWidget {
  final double progress;
  final int elapsed;
  final int total;
  final double accumulated;
  final double estimatedPrice;

  const _ProgressCard({
    required this.progress,
    required this.elapsed,
    required this.total,
    required this.accumulated,
    required this.estimatedPrice,
  });

  @override
  Widget build(BuildContext context) {
    final remaining = (total - elapsed).clamp(0, 9999);
    final pct = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('İlerleme',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
              const Spacer(),
              Text('%$pct',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.accentLight,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ProgressStat(
                  icon: Icons.savings_outlined,
                  label: 'Biriktirilen (tahmini)',
                  value: _formatPrice(accumulated),
                  color: AppColors.ecoGreen,
                  bg: AppColors.ecoGreenLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProgressStat(
                  icon: Icons.hourglass_bottom_rounded,
                  label: 'Kalan Süre',
                  value: remaining == 0 ? 'Tamamlandı!' : '$remaining ay',
                  color: remaining == 0
                      ? AppColors.ecoGreen
                      : AppColors.accent,
                  bg: remaining == 0
                      ? AppColors.ecoGreenLight
                      : AppColors.accentLight,
                ),
              ),
            ],
          ),
          if (estimatedPrice > 0) ...[
            const SizedBox(height: 10),
            _ProgressStat(
              icon: Icons.flag_outlined,
              label: 'Hedef Tutar',
              value: _formatPrice(estimatedPrice),
              color: AppColors.primary,
              bg: AppColors.background,
            ),
          ],
        ],
      ),
    );
  }

  static String _formatPrice(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M ₺';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K ₺';
    return '${v.toStringAsFixed(0)} ₺';
  }
}

class _ProgressStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color bg;
  const _ProgressStat(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color,
      required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.secondary)),
                Text(value,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Grafik ────────────────────────────────────────────────────────────────────

class _ChartCard extends StatelessWidget {
  final Goal goal;
  final int originalMonths;
  final int elapsedMonths;
  final double? currentSavings;
  final int? updatedMonths;

  const _ChartCard({
    required this.goal,
    required this.originalMonths,
    required this.elapsedMonths,
    this.currentSavings,
    this.updatedMonths,
  });

  @override
  Widget build(BuildContext context) {
    final totalX = _maxMonths.toDouble();
    final maxY   = goal.estimatedPrice * 1.1;

    final originalSpots = _buildSpots(goal.monthlySavings, _maxMonths);
    final updatedSpots  = (currentSavings != null && currentSavings! > 0)
        ? _buildSpots(currentSavings!, _maxMonths)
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
          const Text('Aylara göre tahmini birikimin',
              style: TextStyle(fontSize: 12, color: AppColors.secondary)),
          const SizedBox(height: 16),
          // Lejant
          Row(
            children: [
              const _Legend(color: AppColors.accent, label: 'Orijinal plan'),
              if (updatedSpots.isNotEmpty) ...[
                const SizedBox(width: 16),
                const _Legend(color: AppColors.ecoGreen, label: 'Güncel profil'),
              ],
              const SizedBox(width: 16),
              const _Legend(
                  color: AppColors.boycottRed,
                  label: 'Hedef',
                  isDashed: true),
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
                      getTitlesWidget: (v, _) => Text(
                        _shortPrice(v),
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.hint),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: _xInterval(totalX),
                      getTitlesWidget: (v, _) => Text(
                        '${v.toInt()}a',
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.hint),
                      ),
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
                      y: goal.estimatedPrice,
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
                  // Orijinal plan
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
                  // Güncel profil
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

  int get _maxMonths {
    int max = originalMonths;
    if (updatedMonths != null && updatedMonths! > max) max = updatedMonths!;
    if (elapsedMonths > max) max = elapsedMonths;
    return (max + 2).clamp(6, 120);
  }

  static List<FlSpot> _buildSpots(double savings, int totalMonths) {
    return List.generate(
      totalMonths + 1,
      (i) => FlSpot(i.toDouble(), i * savings),
    );
  }

  static double _xInterval(double total) {
    if (total <= 12) return 2;
    if (total <= 24) return 4;
    if (total <= 48) return 6;
    return 12;
  }

  static String _shortPrice(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(0)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDashed;
  const _Legend(
      {required this.color, required this.label, this.isDashed = false});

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

// ── Profil Karşılaştırması ────────────────────────────────────────────────────

class _ProfileComparisonCard extends StatelessWidget {
  final Goal goal;
  final int originalMonths;
  final double currentIncome;
  final double currentExpenses;
  final double currentSavings;
  final int updatedMonths;

  const _ProfileComparisonCard({
    required this.goal,
    required this.originalMonths,
    required this.currentIncome,
    required this.currentExpenses,
    required this.currentSavings,
    required this.updatedMonths,
  });

  @override
  Widget build(BuildContext context) {
    final diff        = updatedMonths - originalMonths;
    final faster      = diff < 0;
    final noChange    = diff == 0;
    final statusColor = noChange
        ? AppColors.hint
        : faster
            ? AppColors.ecoGreen
            : AppColors.boycottRed;
    final statusBg    = noChange
        ? AppColors.background
        : faster
            ? AppColors.ecoGreenLight
            : AppColors.boycottRedLight;
    final statusText  = noChange
        ? 'Plan değişmedi'
        : faster
            ? '${diff.abs()} ay daha erken tamamlanır'
            : '${diff.abs()} ay daha geç tamamlanır';
    final statusIcon  = noChange
        ? Icons.remove_circle_outline
        : faster
            ? Icons.arrow_upward_rounded
            : Icons.arrow_downward_rounded;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Güncel Profile Göre',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
          const SizedBox(height: 4),
          const Text(
              'Profilinizdeki gelir/gider değişimlerine göre güncellendi',
              style: TextStyle(fontSize: 12, color: AppColors.secondary)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CompareCol(
                  label: 'Orijinal Plan',
                  duration: goal.durationText,
                  savings: '${goal.monthlySavings.toStringAsFixed(0)} ₺/ay',
                  color: AppColors.accent,
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: AppColors.divider,
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: _CompareCol(
                  label: 'Güncel Tahmin',
                  duration: updatedMonths <= 0
                      ? '—'
                      : _monthsToText(updatedMonths),
                  savings:
                      '${currentSavings.toStringAsFixed(0)} ₺/ay',
                  color: AppColors.ecoGreen,
                ),
              ),
            ],
          ),
          if (updatedMonths > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                  color: statusBg, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Icon(statusIcon, size: 16, color: statusColor),
                  const SizedBox(width: 8),
                  Text(statusText,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: statusColor)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ProfileRow(
                    icon: Icons.payments_outlined,
                    label: 'Aylık Gelir',
                    value: '${currentIncome.toStringAsFixed(0)} ₺'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ProfileRow(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Aylık Gider',
                    value: '${currentExpenses.toStringAsFixed(0)} ₺'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _monthsToText(int months) {
    if (months <= 0) return '—';
    final y = months ~/ 12;
    final m = months % 12;
    if (y == 0) return '$m ay';
    if (m == 0) return '$y yıl';
    return '$y yıl $m ay';
  }
}

class _CompareCol extends StatelessWidget {
  final String label;
  final String duration;
  final String savings;
  final Color color;
  const _CompareCol(
      {required this.label,
      required this.duration,
      required this.savings,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.hint)),
        const SizedBox(height: 4),
        Text(duration,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color)),
        Text(savings,
            style: const TextStyle(
                fontSize: 12, color: AppColors.secondary)),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.hint),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.hint)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Tavsiye & İpuçları ────────────────────────────────────────────────────────

class _AdviceCard extends StatelessWidget {
  final String advice;
  const _AdviceCard({required this.advice});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warningYellowLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.lightbulb_outline_rounded,
                size: 16, color: AppColors.warningYellow),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AI Tavsiyesi',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
                const SizedBox(height: 4),
                Text(advice,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondary,
                        height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  final List<String> tips;
  const _TipsCard({required this.tips});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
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
                  color: AppColors.sectionRehber,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.checklist_rounded,
                    size: 16, color: AppColors.ecoGreen),
              ),
              const SizedBox(width: 10),
              const Text('Tasarruf İpuçları',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 12),
          ...tips.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(
                          color: AppColors.accentLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text('${e.key + 1}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(e.value,
                            style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.secondary,
                                height: 1.45)),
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
