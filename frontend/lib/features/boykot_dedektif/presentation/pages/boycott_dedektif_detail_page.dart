import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_dedektif_brand_model.dart';
import '../widgets/dedektif_alternatives_section.dart';
import '../widgets/dedektif_brand_card.dart' show kDedektifHeaders;
import '../widgets/dedektif_status_filter.dart';

class BoycottDedektifDetailPage extends StatelessWidget {
  final BoycottDedektifBrand brand;

  const BoycottDedektifDetailPage({super.key, required this.brand});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(brand.status);
    final lightColor = statusLightColor(brand.status);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _DedektifAppBar(brand: brand, color: color, lightColor: lightColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoCard(brand: brand, color: color, lightColor: lightColor),
                  const SizedBox(height: 14),
                  if (brand.reason.isNotEmpty) ...[
                    _ReasonCard(brand: brand, color: color),
                    const SizedBox(height: 14),
                  ],
                  DedektifAlternativesSection(brand: brand),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DedektifAppBar extends StatelessWidget {
  final BoycottDedektifBrand brand;
  final Color color;
  final Color lightColor;

  const _DedektifAppBar(
      {required this.brand, required this.color, required this.lightColor});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: AppColors.background,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_back_rounded,
                size: 20, color: AppColors.primary),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: AppColors.background,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 48),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.divider),
                ),
                clipBehavior: Clip.antiAlias,
                child: brand.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: brand.imageUrl,
                        httpHeaders: kDedektifHeaders,
                        fit: BoxFit.contain,
                        errorWidget: (_, __, ___) =>
                            _InitialsLarge(brand: brand),
                      )
                    : _InitialsLarge(brand: brand),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InitialsLarge extends StatelessWidget {
  final BoycottDedektifBrand brand;
  const _InitialsLarge({required this.brand});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        brand.initials,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final BoycottDedektifBrand brand;
  final Color color;
  final Color lightColor;

  const _InfoCard(
      {required this.brand, required this.color, required this.lightColor});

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
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              brand.category,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary),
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

class _ReasonCard extends StatelessWidget {
  final BoycottDedektifBrand brand;
  final Color color;

  const _ReasonCard({required this.brand, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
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
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.info_outline_rounded,
                    color: color, size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                'Değerlendirme',
                style: TextStyle(
                  color: AppColors.surface,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            brand.reason,
            style: const TextStyle(
              color: Color(0xFFD4D2FF),
              fontSize: 14,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }
}
