import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../boykot/logic/boycott_cubit.dart';
import '../../../boykot/logic/boycott_state.dart';
import '../../../boykot/presentation/pages/boycott_brand_detail_page.dart';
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
              child: Column(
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
          ],
        );
      },
    );
  }
}
