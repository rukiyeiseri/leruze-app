import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class AiErrorCard extends StatelessWidget {
  final VoidCallback onRetry;
  const AiErrorCard({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.boycottRedLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.boycottRed, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'AI yanıt veremedi. Bağlantınızı kontrol edin.',
              style: TextStyle(color: AppColors.boycottRed, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Tekrar Dene',
                style: TextStyle(color: AppColors.boycottRed)),
          ),
        ],
      ),
    );
  }
}
