import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../boykot/logic/boycott_cubit.dart';
import '../../../boykot/logic/boycott_state.dart';
import '../../../boykot/presentation/pages/boycott_brand_detail_page.dart';
import '../../../boykot/presentation/pages/boycott_list_page.dart';
import '../../../boykot/presentation/widgets/boycott_brand_card.dart';

class RecentBoycottBrands extends StatelessWidget {
  const RecentBoycottBrands({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BoycottCubit, BoycottState>(
      builder: (context, state) {
        if (state is! BoycottLoaded) return const SizedBox.shrink();

        final recentBrands = state.brands.take(15).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Son Boykot Markalar',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        'Dikkat edilmesi gereken markalar',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const BoycottListPage()),
                    ),
                    child: const Text(
                      'Tümünü Gör →',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: recentBrands.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => BoycottBrandCardCompact(
                  brand: recentBrands[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          BoycottBrandDetailPage(brand: recentBrands[i]),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const BoycottListPage()),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.boycottRedLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                            Icons.format_list_bulleted_rounded,
                            size: 18,
                            color: AppColors.boycottRed),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tüm Boykot Listesi',
                              style:
                                  Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${state.brands.length} marka • Kategori filtreli',
                              style:
                                  Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppColors.hint, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
