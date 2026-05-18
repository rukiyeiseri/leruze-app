import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/expense_ai_result.dart';

class ExpenseAiCard extends StatelessWidget {
  final ExpenseAiResult result;
  const ExpenseAiCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _EcoMetricsCard(result: result),
        if (result.alternatives.isNotEmpty) ...[
          const SizedBox(height: 10),
          _AlternativesCard(
            alternatives: result.alternatives,
            financialSummary: result.financialSummary,
          ),
        ],
        if (result.tips.isNotEmpty) ...[
          const SizedBox(height: 10),
          _TipsCard(tips: result.tips),
        ],
      ],
    );
  }
}

class _EcoMetricsCard extends StatelessWidget {
  final ExpenseAiResult result;
  const _EcoMetricsCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D2B1A), Color(0xFF1A4A2E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.ecoGreen.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.eco_rounded,
                    size: 14, color: AppColors.ecoGreen),
              ),
              const SizedBox(width: 8),
              const Text(
                'AI Çevre Analizi',
                style: TextStyle(
                  color: AppColors.ecoGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (result.ecoSummary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              result.ecoSummary,
              style: const TextStyle(
                  color: Colors.white60, fontSize: 14, height: 1.4),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              _EcoBox(
                label: 'SU AYAK İZİ',
                value: _fmtWater(result.waterLitres),
                icon: Icons.water_drop_outlined,
                color: const Color(0xFF4FC3F7),
              ),
              const SizedBox(width: 8),
              _EcoBox(
                label: 'KARBON',
                value: '${result.carbonKg.toStringAsFixed(1)} kg',
                icon: Icons.cloud_outlined,
                color: Colors.white54,
              ),
              const SizedBox(width: 8),
              _EcoBox(
                label: 'ARAZİ',
                value: '${result.landM2.toStringAsFixed(1)} m²',
                icon: Icons.landscape_outlined,
                color: AppColors.ecoGreen,
              ),
              const SizedBox(width: 8),
              _EcoBox(
                label: 'AĞAÇ',
                value: '${result.treesCount.toStringAsFixed(1)} adet',
                icon: Icons.park_outlined,
                color: const Color(0xFF81C784),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmtWater(double l) {
    if (l >= 1000) return '${(l / 1000).toStringAsFixed(1)} m³';
    return '${l.toStringAsFixed(0)} L';
  }
}

class _EcoBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _EcoBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white38,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlternativesCard extends StatelessWidget {
  final List<AlternativeBrand> alternatives;
  final String financialSummary;
  const _AlternativesCard({
    required this.alternatives,
    this.financialSummary = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.ecoGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.ecoGreenLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.swap_horiz_rounded,
                    size: 14, color: AppColors.ecoGreen),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Boykot Dışı Alternatifler',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.ecoGreenLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'DOĞRULANMIŞ',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ecoGreen,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          if (financialSummary.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.savings_outlined,
                      size: 14, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      financialSummary,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.accent,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          ...alternatives.map((alt) => _AltRow(alt: alt)),
        ],
      ),
    );
  }
}

class _AltRow extends StatelessWidget {
  final AlternativeBrand alt;
  const _AltRow({required this.alt});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.ecoGreenLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Icon(Icons.storefront_outlined,
                      size: 14, color: AppColors.ecoGreen),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                alt.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _DiffChip(
                    label: 'Fiyat',
                    pct: alt.priceDiffPct,
                    icon: Icons.attach_money_rounded,
                    isFinancial: true),
                const SizedBox(width: 6),
                _DiffChip(
                    label: 'Su',
                    pct: alt.waterDiffPct,
                    icon: Icons.water_drop_outlined),
                const SizedBox(width: 6),
                _DiffChip(
                    label: 'Karbon',
                    pct: alt.carbonDiffPct,
                    icon: Icons.cloud_outlined),
                const SizedBox(width: 6),
                _DiffChip(
                    label: 'Arazi',
                    pct: alt.landDiffPct,
                    icon: Icons.landscape_outlined),
                const SizedBox(width: 6),
                _DiffChip(
                    label: 'Ağaç',
                    pct: alt.treesDiffPct,
                    icon: Icons.park_outlined),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiffChip extends StatelessWidget {
  final String label;
  final double pct;
  final IconData icon;
  final bool isFinancial;

  const _DiffChip({
    required this.label,
    required this.pct,
    required this.icon,
    this.isFinancial = false,
  });

  @override
  Widget build(BuildContext context) {
    // For eco metrics: negative = less consumption = better (green)
    // For financial (price): negative = cheaper = better (accent/blue)
    final isBetter = pct <= 0;
    final Color color;
    final Color bg;
    if (isFinancial) {
      color = isBetter ? AppColors.accent : AppColors.boycottRed;
      bg = isBetter ? AppColors.accentLight : AppColors.boycottRedLight;
    } else {
      color = isBetter ? AppColors.ecoGreen : AppColors.boycottRed;
      bg = isBetter ? AppColors.ecoGreenLight : AppColors.boycottRedLight;
    }
    final sign = pct > 0 ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            '$label $sign${pct.toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.warningYellowLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.lightbulb_outline_rounded,
                    size: 14, color: AppColors.warningYellow),
              ),
              const SizedBox(width: 8),
              const Text(
                'Çevre Dostu İpuçları',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...tips.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(
                          color: AppColors.warningYellowLight,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Center(
                          child: Text(
                            '${e.key + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.warningYellow,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.value,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.secondary,
                            height: 1.45,
                          ),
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
