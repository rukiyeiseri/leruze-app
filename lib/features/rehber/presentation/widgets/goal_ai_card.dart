import 'package:flutter/material.dart';
import '../../data/model/goal_ai_result.dart';
import '../../../../core/themes/app_theme.dart';

class GoalAiCard extends StatelessWidget {
  final GoalAiResult result;
  final String goalName;
  final String goalCategory;

  const GoalAiCard({
    super.key,
    required this.result,
    required this.goalName,
    required this.goalCategory,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _HeaderCard(result: result, goalName: goalName),
        const SizedBox(height: 10),
        _SpendingComparisonCard(result: result),
        const SizedBox(height: 10),
        _StatsRow(result: result),
        if (result.mainAdvice.isNotEmpty) ...[
          const SizedBox(height: 10),
          _AdviceCard(advice: result.mainAdvice),
        ],
        if (result.tips.isNotEmpty) ...[
          const SizedBox(height: 10),
          _TipsCard(tips: result.tips),
        ],
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final GoalAiResult result;
  final String goalName;

  const _HeaderCard({required this.result, required this.goalName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.accent, size: 15),
              ),
              const SizedBox(width: 9),
              const Text(
                'Gemini AI Analizi',
                style: TextStyle(
                    color: AppColors.onPrimaryMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('"$goalName"',
              style: const TextStyle(color: Colors.white60, fontSize: 13)),
          const SizedBox(height: 4),
          const Text('hedefine ulaşma süresi',
              style: TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            result.durationText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.5,
              height: 1,
            ),
          ),
          if (result.estimatedPrice > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search_rounded,
                      size: 14, color: Colors.white54),
                  const SizedBox(width: 6),
                  Text(
                    'Tahmini fiyat: ${_formatPrice(result.estimatedPrice)}',
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
          if (result.priceExplanation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              result.priceExplanation,
              style: const TextStyle(
                  color: Colors.white38, fontSize: 12, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1)} M ₺';
    }
    if (price >= 1000) {
      final s = price.toStringAsFixed(0);
      final buf = StringBuffer();
      for (int i = 0; i < s.length; i++) {
        if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
        buf.write(s[i]);
      }
      return '${buf.toString()} ₺';
    }
    return '${price.toStringAsFixed(0)} ₺';
  }
}

class _SpendingComparisonCard extends StatelessWidget {
  final GoalAiResult result;
  const _SpendingComparisonCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final diff = (result.targetMonthlyExpenses - result.actualMonthlyExpenses).abs();
    final isUnder = result.isUnderBudget;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnder ? AppColors.ecoGreenLight : AppColors.boycottRedLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isUnder
                    ? Icons.thumb_up_outlined
                    : Icons.warning_amber_rounded,
                size: 16,
                color: isUnder ? AppColors.ecoGreen : AppColors.boycottRed,
              ),
              const SizedBox(width: 8),
              Text(
                isUnder ? 'Bütçenin Altındasın!' : 'Bütçeyi Aştın',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isUnder ? AppColors.ecoGreen : AppColors.boycottRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SpendRow(
                  label: 'Hedef Harcama',
                  value: '${result.targetMonthlyExpenses.toStringAsFixed(0)} ₺',
                  isUnder: isUnder,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SpendRow(
                  label: 'Gerçek Harcama',
                  value: '${result.actualMonthlyExpenses.toStringAsFixed(0)} ₺',
                  isUnder: isUnder,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isUnder
                  ? AppColors.ecoGreen.withValues(alpha: 0.12)
                  : AppColors.boycottRed.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isUnder
                  ? 'Hedefinden ${diff.toStringAsFixed(0)} ₺ daha az harcadın — süre kısalıyor!'
                  : 'Hedefini ${diff.toStringAsFixed(0)} ₺ aştın — süre uzuyor.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isUnder ? AppColors.ecoGreen : AppColors.boycottRed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isUnder;

  const _SpendRow({
    required this.label,
    required this.value,
    required this.isUnder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: isUnder ? AppColors.ecoGreen : AppColors.boycottRed)),
        Text(value,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isUnder ? AppColors.ecoGreen : AppColors.boycottRed)),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final GoalAiResult result;
  const _StatsRow({required this.result});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.savings_outlined,
            iconColor: AppColors.ecoGreen,
            bgColor: AppColors.ecoGreenLight,
            label: 'Aylık Tasarruf',
            value: '${result.monthlySavings.toStringAsFixed(0)} ₺',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.flag_outlined,
            iconColor: AppColors.accent,
            bgColor: AppColors.accentLight,
            label: 'Hedef Tutar',
            value: result.estimatedPrice > 0
                ? _shortPrice(result.estimatedPrice)
                : '-',
          ),
        ),
      ],
    );
  }

  String _shortPrice(double price) {
    if (price >= 1000000) return '${(price / 1000000).toStringAsFixed(1)}M ₺';
    if (price >= 1000) return '${(price / 1000).toStringAsFixed(0)}K ₺';
    return '${price.toStringAsFixed(0)} ₺';
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: bgColor, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.hint)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
                        fontSize: 13,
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
                      fontSize: 13,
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
                        width: 20,
                        height: 20,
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
