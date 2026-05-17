import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class EcologicalImpactBanner extends StatelessWidget {
  const EcologicalImpactBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(
          children: [
            Text('♻️', style: TextStyle(fontSize: 20)),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ekolojik Etki',
                      style: TextStyle(
                          color: AppColors.onPrimaryMuted,
                          fontSize: 11,
                          letterSpacing: 0.5)),
                  SizedBox(height: 2),
                  Text('Düşük Karbon',
                      style: TextStyle(
                          color: AppColors.surface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 2),
                  Text(
                    'Bu ay sürdürülebilir seçimlerinizle %12 tasarruf ettiniz.',
                    style: TextStyle(
                        color: AppColors.onPrimaryMuted, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
