import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_brand_model.dart';

class BrandDetailAppBar extends StatelessWidget {
  final BoycottBrand brand;
  const BrandDetailAppBar({super.key, required this.brand});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.surface,
      elevation: 0,
      expandedHeight: 200,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.arrow_back_rounded,
                size: 20, color: AppColors.primary),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: AppColors.surface,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 48),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(18),
                ),
                clipBehavior: Clip.antiAlias,
                child: brand.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: brand.imageUrl,
                        fit: BoxFit.contain,
                        placeholder: (_, __) =>
                            _LogoPlaceholder(initials: brand.initials),
                        errorWidget: (_, __, ___) =>
                            _LogoPlaceholder(initials: brand.initials),
                      )
                    : _LogoPlaceholder(initials: brand.initials),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoPlaceholder extends StatelessWidget {
  final String initials;
  const _LogoPlaceholder({required this.initials});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(initials,
          style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.secondary)),
    );
  }
}
