import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/found_brand.dart';

class BrandLogoPreview extends StatelessWidget {
  final FoundBrand brand;
  const BrandLogoPreview({super.key, required this.brand});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: CachedNetworkImage(
              imageUrl: brand.imageUrl,
              fit: BoxFit.contain,
              placeholder: (_, __) => _Initials(brand.brandName),
              errorWidget: (_, __, ___) => _Initials(brand.brandName),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brand.brandName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: brand.fromDedektif
                            ? AppColors.warningYellowLight
                            : AppColors.boycottRedLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        brand.fromDedektif ? 'Boykot Dedektif' : 'Boykot.co',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: brand.fromDedektif
                              ? AppColors.warningYellow
                              : AppColors.boycottRed,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      brand.category,
                      style: const TextStyle(fontSize: 12, color: AppColors.secondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded, size: 20, color: AppColors.ecoGreen),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  final String name;
  const _Initials(this.name);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        name[0].toUpperCase(),
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}
