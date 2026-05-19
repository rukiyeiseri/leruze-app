import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class EmptyGoals extends StatelessWidget {
  const EmptyGoals({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.flag_outlined, size: 32, color: AppColors.hint),
            SizedBox(height: 8),
            Text(
              'Henüz hedef belirlemediniz.',
              style: TextStyle(color: AppColors.hint, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
