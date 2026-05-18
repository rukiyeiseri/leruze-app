import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/sustainability_calc.dart';
import '../../../harcama/data/model/expense_analysis.dart';
import '../../../harcama/data/model/expense_model.dart';

class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final ExpenseAnalysis? analysis;
  final bool isAnalyzing;
  final bool isAnalyzed;
  final bool hasAnalysisError;
  final VoidCallback onAnalyze;

  const ExpenseCard({
    super.key,
    required this.expense,
    required this.onAnalyze,
    this.analysis,
    this.isAnalyzing = false,
    this.isAnalyzed = false,
    this.hasAnalysisError = false,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00', 'tr_TR');
    final dateFmt = DateFormat('d MMMM • ', 'tr_TR');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ─────────────────────────────────────────────────────────
          Row(
            children: [
              _BrandLogo(expense: expense),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            expense.brandName,
                            style: Theme.of(context).textTheme.titleLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (expense.isBoycotted) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.warningYellow,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'BOYKOT',
                              style: TextStyle(
                                color: AppColors.surface,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                        if (!expense.isBoycotted)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(Icons.check_circle_rounded,
                                size: 16, color: AppColors.ecoGreen),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${dateFmt.format(expense.date)}${expense.category}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '₺${fmt.format(expense.amount)}',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Eco metrics ────────────────────────────────────────────────────
          if (isAnalyzing)
            _AnalyzingRow()
          else if (analysis != null)
            Row(
              children: [
                _MetricBox(
                    label: 'SU AYAK İZİ',
                    value: SustainabilityCalc.formatWater(analysis!.waterLitres),
                    good: analysis!.waterLitres < 500),
                const SizedBox(width: 8),
                _MetricBox(
                    label: 'KARBON',
                    value: SustainabilityCalc.formatCarbon(analysis!.carbonKg),
                    good: analysis!.carbonKg < 5),
                const SizedBox(width: 8),
                _MetricBox(
                    label: 'ARAZİ',
                    value: SustainabilityCalc.formatLand(analysis!.landM2),
                    good: analysis!.landM2 < 5),
              ],
            )
          else
            _AiPromptRow(onAnalyze: onAnalyze, hasError: hasAnalysisError),

          // ── Error retry ────────────────────────────────────────────────────
          if (hasAnalysisError && !isAnalyzing)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 14, color: AppColors.boycottRed),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'AI yanıt veremedi.',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.boycottRed),
                    ),
                  ),
                  GestureDetector(
                    onTap: onAnalyze,
                    child: const Text(
                      'Tekrar dene',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.boycottRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ── Bottom row ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (!isAnalyzing && !isAnalyzed && !hasAnalysisError)
                  GestureDetector(
                    onTap: onAnalyze,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.ecoGreenLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome_rounded,
                              size: 13, color: AppColors.ecoGreen),
                          SizedBox(width: 5),
                          Text(
                            'AI Analiz',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ecoGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                const Row(
                  children: [
                    Icon(Icons.swipe_left_rounded,
                        size: 13, color: AppColors.hint),
                    SizedBox(width: 4),
                    Text(
                      'silmek için sola kaydır',
                      style: TextStyle(fontSize: 12, color: AppColors.hint),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyzingRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.ecoGreenLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: AppColors.ecoGreen),
          ),
          SizedBox(width: 10),
          Text(
            'AI çevresel etki hesaplanıyor...',
            style: TextStyle(fontSize: 14, color: AppColors.ecoGreen,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _AiPromptRow extends StatelessWidget {
  final VoidCallback onAnalyze;
  final bool hasError;

  const _AiPromptRow({required this.onAnalyze, this.hasError = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAnalyze,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.ecoGreenLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 15, color: AppColors.ecoGreen),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Çevresel etkinizi ölçün',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'AI Analiz ile su, karbon ve arazi ayak izini hesapla',
                    style: TextStyle(fontSize: 13, color: AppColors.secondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.hint),
          ],
        ),
      ),
    );
  }
}

class _BrandLogo extends StatelessWidget {
  final Expense expense;
  const _BrandLogo({required this.expense});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: expense.imageUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: expense.imageUrl,
              fit: BoxFit.contain,
              placeholder: (_, __) => _Initials(text: expense.initials),
              errorWidget: (_, __, ___) => _Initials(text: expense.initials),
            )
          : _Initials(text: expense.initials),
    );
  }
}

class _Initials extends StatelessWidget {
  final String text;
  const _Initials({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final bool good;

  const _MetricBox({
    required this.label,
    required this.value,
    required this.good,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.hint,
                  letterSpacing: 0.5),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary),
            ),
            const SizedBox(height: 4),
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: good ? AppColors.ecoGreen : AppColors.boycottRed,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
