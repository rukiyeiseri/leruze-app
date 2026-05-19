import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/found_brand.dart';

class FoundBrandsRow extends StatelessWidget {
  final List<FoundBrand> brands;
  final FoundBrand? confirmed;
  final ValueChanged<FoundBrand> onConfirm;

  const FoundBrandsRow({
    super.key,
    required this.brands,
    required this.confirmed,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.search_rounded, size: 14, color: AppColors.secondary),
            SizedBox(width: 6),
            Text(
              'Tespit edilen markalar — birini seçin:',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: brands.map((b) {
            final isConfirmed = confirmed?.brandName == b.brandName;
            final Color borderColor;
            final Color bgColor;
            final Color textColor;

            if (isConfirmed) {
              borderColor =
                  b.isBoycotted ? AppColors.boycottRed : AppColors.warningYellow;
              bgColor = b.isBoycotted
                  ? AppColors.boycottRedLight
                  : AppColors.warningYellowLight;
              textColor =
                  b.isBoycotted ? AppColors.boycottRed : AppColors.warningYellow;
            } else {
              borderColor = AppColors.divider;
              bgColor = AppColors.surface;
              textColor = AppColors.secondary;
            }

            return GestureDetector(
              onTap: () => onConfirm(b),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BrandChipLogo(
                      imageUrl: b.imageUrl,
                      initials: b.brandName[0].toUpperCase(),
                    ),
                    const SizedBox(width: 7),
                    if (b.isBoycotted)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.warning_rounded,
                          size: 12,
                          color: isConfirmed ? AppColors.boycottRed : AppColors.hint,
                        ),
                      ),
                    Text(
                      b.brandName,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: b.fromDedektif
                            ? AppColors.warningYellowLight
                            : AppColors.boycottRedLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        b.fromDedektif ? 'Dedektif' : 'Boykot.co',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: b.fromDedektif
                              ? AppColors.warningYellow
                              : AppColors.boycottRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class BrandChipLogo extends StatelessWidget {
  final String imageUrl;
  final String initials;
  const BrandChipLogo({super.key, required this.imageUrl, required this.initials});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(6),
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
              errorWidget: (_, __, ___) => Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            )
          : Center(
              child: Text(
                initials,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ),
    );
  }
}
