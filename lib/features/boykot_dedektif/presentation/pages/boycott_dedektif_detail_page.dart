import 'package:flutter/material.dart';
import '../../data/model/boycott_dedektif_brand_model.dart';
import '../widgets/dedektif_alternatives_section.dart';
import '../widgets/dedektif_app_bar.dart';
import '../widgets/dedektif_info_card.dart';
import '../widgets/dedektif_reason_card.dart';
import '../widgets/dedektif_status_filter.dart';

class BoycottDedektifDetailPage extends StatelessWidget {
  final BoycottDedektifBrand brand;
  final String? boycottCoReason;

  const BoycottDedektifDetailPage({
    super.key,
    required this.brand,
    this.boycottCoReason,
  });

  @override
  Widget build(BuildContext context) {
    final color = statusColor(brand.status);
    final lightColor = statusLightColor(brand.status);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          DedektifAppBar(brand: brand, color: color, lightColor: lightColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DedektifInfoCard(
                      brand: brand, color: color, lightColor: lightColor),
                  const SizedBox(height: 14),
                  if (brand.reason.isNotEmpty ||
                      (boycottCoReason != null &&
                          boycottCoReason!.isNotEmpty)) ...[
                    DedektifReasonCard(
                      brand: brand,
                      color: color,
                      boycottCoReason: boycottCoReason,
                    ),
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
