import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class EmptyScreen extends StatelessWidget {
  const EmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.receipt_long_outlined,
              size: 56, color: AppColors.hint),
          const SizedBox(height: 12),
          Text(
            'Bu ay harcama yok',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: AppColors.secondary),
          ),
          const SizedBox(height: 6),
          const Text(
            'Yeni harcama eklemek için + düğmesine basın',
            style: TextStyle(fontSize: 13, color: AppColors.hint),
          ),
        ],
      ),
    );
  }
}
