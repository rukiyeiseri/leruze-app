import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Column(
        children: [
          _LegendItem(
              color: AppColors.ecoGreen, label: 'Gıda (Market & Yemek)'),
          SizedBox(height: 6),
          _LegendItem(
              color: AppColors.warningYellow,
              label: 'Alışveriş (Giyim & Elektronik)'),
          SizedBox(height: 6),
          _LegendItem(
              color: AppColors.primary,
              label: 'Ulaşım (Akaryakıt & Taksi)'),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.secondary)),
      ],
    );
  }
}
