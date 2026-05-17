import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class BoycottEmptyScreen extends StatelessWidget {
  const BoycottEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, size: 52, color: AppColors.hint),
          const SizedBox(height: 12),
          Text('Sonuç bulunamadı',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: AppColors.secondary)),
        ],
      ),
    );
  }
}
