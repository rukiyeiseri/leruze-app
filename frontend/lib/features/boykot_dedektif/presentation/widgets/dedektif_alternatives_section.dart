import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_dedektif_brand_model.dart';
import 'dedektif_brand_card.dart' show kDedektifHeaders;

class DedektifAlternativesSection extends StatelessWidget {
  final BoycottDedektifBrand brand;

  const DedektifAlternativesSection({super.key, required this.brand});

  @override
  Widget build(BuildContext context) {
    if (brand.alternatives.isEmpty) return const SizedBox.shrink();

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
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.ecoGreenLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.swap_horiz_rounded,
                    color: AppColors.ecoGreen, size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                'Alternatif Markalar',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: brand.alternatives.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final name = brand.alternatives[i];
                final imgUrl = i < brand.alternativeImages.length
                    ? brand.alternativeImages[i]
                    : '';
                return _AlternativeChip(name: name, imageUrl: imgUrl);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AlternativeChip extends StatelessWidget {
  final String name;
  final String imageUrl;

  const _AlternativeChip({required this.name, required this.imageUrl});

  String get _initials {
    final words = name.trim().split(' ');
    if (words.isEmpty) return '?';
    if (words.length == 1) return words[0].isEmpty ? '?' : words[0][0].toUpperCase();
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          clipBehavior: Clip.antiAlias,
          child: imageUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: imageUrl,
                  httpHeaders: kDedektifHeaders,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => _InitialsBox(initials: _initials),
                  errorWidget: (_, __, ___) =>
                      _InitialsBox(initials: _initials),
                )
              : _InitialsBox(initials: _initials),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 64,
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _InitialsBox extends StatelessWidget {
  final String initials;
  const _InitialsBox({required this.initials});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}
