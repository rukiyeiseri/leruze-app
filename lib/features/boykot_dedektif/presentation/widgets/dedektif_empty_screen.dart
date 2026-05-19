import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class DedektifEmptyScreen extends StatelessWidget {
  const DedektifEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, size: 48, color: AppColors.hint),
          const SizedBox(height: 12),
          Text('Sonuç bulunamadı',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          const Text(
            'Farklı bir arama terimi deneyin.',
            style: TextStyle(color: AppColors.secondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
