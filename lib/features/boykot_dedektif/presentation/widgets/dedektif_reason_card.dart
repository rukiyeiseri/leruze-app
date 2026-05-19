import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_dedektif_brand_model.dart';

class DedektifReasonCard extends StatelessWidget {
  final BoycottDedektifBrand brand;
  final Color color;
  final String? boycottCoReason;

  const DedektifReasonCard({
    super.key,
    required this.brand,
    required this.color,
    this.boycottCoReason,
  });

  @override
  Widget build(BuildContext context) {
    final hasCoReason =
        boycottCoReason != null && boycottCoReason!.isNotEmpty;
    final hasDedektifReason = brand.reason.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.info_outline_rounded, color: color, size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                'Boykot Nedenleri',
                style: TextStyle(
                  color: AppColors.surface,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (hasCoReason) ...[
            const SizedBox(height: 16),
            const DedektifSourceLabel(
              icon: Icons.shield_outlined,
              label: 'Boykot.co',
              color: AppColors.boycottRed,
            ),
            const SizedBox(height: 8),
            Text(
              boycottCoReason!,
              style: const TextStyle(
                color: Color(0xFFD4D2FF),
                fontSize: 14,
                height: 1.65,
              ),
            ),
          ],
          if (hasDedektifReason) ...[
            if (hasCoReason) ...[
              const SizedBox(height: 16),
              const Divider(color: Colors.white12, height: 1),
            ],
            const SizedBox(height: 16),
            const DedektifSourceLabel(
              icon: Icons.search_rounded,
              label: 'Boykot Dedektifi',
              color: AppColors.sectionAktivite,
            ),
            const SizedBox(height: 8),
            Text(
              brand.reason,
              style: const TextStyle(
                color: Color(0xFFD4D2FF),
                fontSize: 14,
                height: 1.65,
              ),
            ),
          ],
          if (!hasCoReason && !hasDedektifReason) ...[
            const SizedBox(height: 14),
            const Text(
              'Bu marka boykot listesinde yer almaktadır.',
              style: TextStyle(
                color: Color(0xFFD4D2FF),
                fontSize: 14,
                height: 1.65,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DedektifSourceLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const DedektifSourceLabel({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
