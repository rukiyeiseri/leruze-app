import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_brand_model.dart';
import '../widgets/brand_detail_app_bar.dart';
import '../widgets/brand_info_card.dart';
import '../widgets/boycott_reason_card.dart';
import '../widgets/llm_placeholder_card.dart';

class BoycottBrandDetailPage extends StatelessWidget {
  final BoycottBrand brand;

  const BoycottBrandDetailPage({super.key, required this.brand});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          BrandDetailAppBar(brand: brand),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BrandInfoCard(brand: brand),
                  const SizedBox(height: 14),
                  BoycottReasonCard(reason: brand.reason),
                  const SizedBox(height: 14),
                  LLMPlaceholderCard(category: brand.category),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
