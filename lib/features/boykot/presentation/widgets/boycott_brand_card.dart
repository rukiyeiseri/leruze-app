import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_brand_model.dart';

class BoycottBrandCard extends StatelessWidget {
  final BoycottBrand brand;
  final VoidCallback onTap;

  const BoycottBrandCard(
      {super.key, required this.brand, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            _BrandLogo(brand: brand),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          brand.brandName,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const _BoycottChip(),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    brand.category,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (brand.shortDescription.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      brand.shortDescription,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondary,
                          height: 1.3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.hint, size: 20),
          ],
        ),
      ),
    );
  }
}

class _BrandLogo extends StatelessWidget {
  final BoycottBrand brand;
  const _BrandLogo({required this.brand});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: brand.imageUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: brand.imageUrl,
              fit: BoxFit.contain,
              placeholder: (_, __) => _Initials(brand: brand),
              errorWidget: (_, __, ___) => _Initials(brand: brand),
            )
          : _Initials(brand: brand),
    );
  }
}

class _Initials extends StatelessWidget {
  final BoycottBrand brand;
  const _Initials({required this.brand});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        brand.initials,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}

class _BoycottChip extends StatelessWidget {
  const _BoycottChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.boycottRedLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        'BOYKOT',
        style: TextStyle(
          color: AppColors.boycottRed,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ─── Compact horizontal card ──────────────────────────────────────────────────
class BoycottBrandCardCompact extends StatelessWidget {
  final BoycottBrand brand;
  final VoidCallback onTap;

  const BoycottBrandCardCompact(
      {super.key, required this.brand, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.antiAlias,
              child: brand.imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: brand.imageUrl,
                      fit: BoxFit.contain,
                      errorWidget: (_, __, ___) => Center(
                        child: Text(brand.initials,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.secondary)),
                      ),
                    )
                  : Center(
                      child: Text(brand.initials,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondary)),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              brand.brandName,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              brand.category,
              style:
                  const TextStyle(fontSize: 10, color: AppColors.secondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.boycottRedLight,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'BOYKOT',
                style: TextStyle(
                  color: AppColors.boycottRed,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
