import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class GuideInfoCards extends StatelessWidget {
  const GuideInfoCards({super.key});

  static const _cards = [
    (Icons.info_outline_rounded, 'Boykot Nedir?',
        'Bir ürün veya markayı etik gerekçelerle satın almayı reddederek protesto etme eylemi.'),
    (Icons.shopping_bag_outlined, 'Nasıl Boykot Yapılır?',
        'Listedeki markaların ürünlerini almaktan kaçının. Yerli ve etik alternatiflere yönelin.'),
    (Icons.public_rounded, 'Küresel Etki',
        'Milyonlarca bilinçli tüketicinin ortak hareketi şirket politikalarını değiştirebilir.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _cards
          .map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.sectionRehber,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(c.$1, size: 16, color: AppColors.ecoGreen),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.$2,
                                style:
                                    Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(c.$3,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ))
          .toList(),
    );
  }
}
