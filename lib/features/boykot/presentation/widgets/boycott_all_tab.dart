import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../boykot_dedektif/data/model/boycott_dedektif_brand_model.dart';
import '../../../boykot_dedektif/presentation/widgets/dedektif_brand_card.dart';
import '../../data/model/boycott_brand_model.dart';
import 'boycott_brand_card.dart';

class BoycottAllTab extends StatelessWidget {
  final bool boykotcoLoaded;
  final bool dedektifLoaded;
  final List<BoycottBrand> boykotcoBrands;
  final List<BoycottDedektifBrand> dedektifBrands;
  final ValueChanged<BoycottBrand> onBoykotcoTap;
  final ValueChanged<BoycottDedektifBrand> onDedektifTap;

  const BoycottAllTab({
    super.key,
    required this.boykotcoLoaded,
    required this.dedektifLoaded,
    required this.boykotcoBrands,
    required this.dedektifBrands,
    required this.onBoykotcoTap,
    required this.onDedektifTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: BoycottSectionHeader(
            title: 'Boykot.co',
            count: boykotcoLoaded ? boykotcoBrands.length : null,
            color: AppColors.boycottRed,
            lightColor: AppColors.boycottRedLight,
          ),
        ),
        if (!boykotcoLoaded)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
            ),
          )
        else if (boykotcoBrands.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              child: Text("Boykot.co'da sonuç bulunamadı.",
                  style: TextStyle(color: AppColors.secondary)),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => BoycottBrandCard(
                brand: boykotcoBrands[i],
                onTap: () => onBoykotcoTap(boykotcoBrands[i]),
              ),
              childCount: boykotcoBrands.length,
            ),
          ),
        SliverToBoxAdapter(
          child: BoycottSectionHeader(
            title: 'Boykot Dedektif',
            count: dedektifLoaded ? dedektifBrands.length : null,
            color: AppColors.warningYellow,
            lightColor: AppColors.warningYellowLight,
          ),
        ),
        if (!dedektifLoaded)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
            ),
          )
        else if (dedektifBrands.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              child: Text("Boykot Dedektif'te sonuç bulunamadı.",
                  style: TextStyle(color: AppColors.secondary)),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => DedektifBrandCard(
                brand: dedektifBrands[i],
                onTap: () => onDedektifTap(dedektifBrands[i]),
              ),
              childCount: dedektifBrands.length,
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class BoycottSectionHeader extends StatelessWidget {
  final String title;
  final int? count;
  final Color color;
  final Color lightColor;

  const BoycottSectionHeader({
    super.key,
    required this.title,
    this.count,
    required this.color,
    required this.lightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          if (count != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: lightColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count marka',
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
