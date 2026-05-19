import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_dedektif_brand_model.dart';

class DedektifInfoCard extends StatelessWidget {
  final BoycottDedektifBrand brand;
  final Color color;
  final Color lightColor;

  const DedektifInfoCard({
    super.key,
    required this.brand,
    required this.color,
    required this.lightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(brand.brandName,
                    style: Theme.of(context).textTheme.headlineMedium),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: lightColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  brand.statusLabel,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              brand.category,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          ),
          if (brand.parentCompany != null) ...[
            const SizedBox(height: 14),
            const Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.corporate_fare_rounded,
                    size: 14, color: AppColors.hint),
                const SizedBox(width: 6),
                Text(
                  brand.parentCompany!,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.secondary),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
