import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_dedektif_brand_model.dart';
import 'dedektif_status_filter.dart';

class DedektifBrandCard extends StatelessWidget {
  final BoycottDedektifBrand brand;
  final VoidCallback onTap;

  const DedektifBrandCard(
      {super.key, required this.brand, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(brand.status);
    final lightColor = statusLightColor(brand.status);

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
            _Logo(brand: brand),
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
                      _StatusChip(
                          label: brand.statusLabel,
                          color: color,
                          lightColor: lightColor),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    brand.category,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (brand.parentCompany != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      brand.parentCompany!,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.hint),
                      maxLines: 1,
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

class _Logo extends StatelessWidget {
  final BoycottDedektifBrand brand;
  const _Logo({required this.brand});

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
      child: buildBrandImage(brand.imageUrl, _Initials(brand: brand)),
    );
  }
}

/// Web'de CORS olmadığından Image.network (img tag), mobilde CachedNetworkImage.
Widget buildBrandImage(String url, Widget placeholder) {
  if (url.isEmpty) return placeholder;
  if (kIsWeb) {
    return Image.network(
      url,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
  return CachedNetworkImage(
    imageUrl: url,
    httpHeaders: kDedektifHeaders,
    fit: BoxFit.contain,
    placeholder: (_, __) => placeholder,
    errorWidget: (_, __, ___) => placeholder,
  );
}

const kDedektifHeaders = {
  'Referer': 'https://boykotdedektifi.com/',
  'User-Agent':
      'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36',
};

class _Initials extends StatelessWidget {
  final BoycottDedektifBrand brand;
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

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color lightColor;

  const _StatusChip(
      {required this.label, required this.color, required this.lightColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
