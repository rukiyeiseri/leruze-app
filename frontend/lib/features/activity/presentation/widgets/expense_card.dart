import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/sustainability_calc.dart';
import '../../../harcama/data/model/expense_model.dart';

class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final bool isAnalyzing;
  final bool isAnalyzed;
  final bool hasAnalysisError;
  final VoidCallback onAnalyze;

  const ExpenseCard({
    super.key,
    required this.expense,
    required this.onAnalyze,
    this.isAnalyzing = false,
    this.isAnalyzed = false,
    this.hasAnalysisError = false,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00', 'tr_TR');
    final dateFmt = DateFormat('d MMMM • ', 'tr_TR');
    final water = SustainabilityCalc.formatWater(expense.waterFootprint);
    final carbon = SustainabilityCalc.formatCarbon(expense.carbon);
    final land = SustainabilityCalc.formatLand(expense.landUse);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                                fontSize: 9,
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
                                size: 15, color: AppColors.ecoGreen),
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
                    fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MetricBox(
                  label: 'SU AYAK İZİ',
                  value: water,
                  good: expense.waterFootprint < 500),
              const SizedBox(width: 8),
              _MetricBox(
                  label: 'KARBON',
                  value: carbon,
                  good: expense.carbon < 5),
              const SizedBox(width: 8),
              _MetricBox(
                  label: 'ARAZİ', value: land, good: expense.landUse < 5),
            ],
          ),
          const SizedBox(height: 10),
          if (hasAnalysisError)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 13, color: AppColors.boycottRed),
                  const SizedBox(width: 6),
                  const Expanded(
                    child: Text(
                      'AI yanıt veremedi.',
                      style: TextStyle(
                          fontSize: 11, color: AppColors.boycottRed),
                    ),
                  ),
                  GestureDetector(
                    onTap: onAnalyze,
                    child: const Text(
                      'Tekrar dene',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.boycottRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isAnalyzing)
                const Row(
                  children: [
                    SizedBox(
                      width: 11,
                      height: 11,
                      child: CircularProgressIndicator(
                          strokeWidth: 1.5, color: AppColors.ecoGreen),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Analiz ediliyor...',
                      style:
                          TextStyle(fontSize: 11, color: AppColors.ecoGreen),
                    ),
                  ],
                )
              else if (!isAnalyzed)
                GestureDetector(
                  onTap: onAnalyze,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.ecoGreenLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome_rounded,
                            size: 12, color: AppColors.ecoGreen),
                        SizedBox(width: 5),
                        Text(
                          'AI Analiz',
                          style: TextStyle(
                            fontSize: 11,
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
                    style: TextStyle(fontSize: 10, color: AppColors.hint),
                  ),
                ],
              ),
            ],
          ),
        ],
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
      width: 50,
      height: 50,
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
          fontSize: 16,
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppColors.hint,
                  letterSpacing: 0.5),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 12,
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
