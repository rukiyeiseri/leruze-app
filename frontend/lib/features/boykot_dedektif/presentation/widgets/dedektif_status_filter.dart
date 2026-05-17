import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_dedektif_brand_model.dart';

enum DedektifStatusFilter { all, boycotted, suspicious, clean }

class DedektifStatusFilterBar extends StatelessWidget {
  final DedektifStatusFilter selected;
  final ValueChanged<DedektifStatusFilter> onSelect;

  const DedektifStatusFilterBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          _StatusChip(
            label: 'Tümü',
            color: AppColors.primary,
            lightColor: AppColors.background,
            isSelected: selected == DedektifStatusFilter.all,
            onTap: () => onSelect(DedektifStatusFilter.all),
          ),
          const SizedBox(width: 8),
          _StatusChip(
            label: 'BOYKOT',
            color: AppColors.boycottRed,
            lightColor: AppColors.boycottRedLight,
            isSelected: selected == DedektifStatusFilter.boycotted,
            onTap: () => onSelect(DedektifStatusFilter.boycotted),
          ),
          const SizedBox(width: 8),
          _StatusChip(
            label: 'ŞÜPHELİ',
            color: AppColors.warningYellow,
            lightColor: AppColors.warningYellowLight,
            isSelected: selected == DedektifStatusFilter.suspicious,
            onTap: () => onSelect(DedektifStatusFilter.suspicious),
          ),
          const SizedBox(width: 8),
          _StatusChip(
            label: 'TEMİZ',
            color: AppColors.ecoGreen,
            lightColor: AppColors.ecoGreenLight,
            isSelected: selected == DedektifStatusFilter.clean,
            onTap: () => onSelect(DedektifStatusFilter.clean),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color lightColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.color,
    required this.lightColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.secondary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}

Color statusColor(DedektifBrandStatus status) {
  switch (status) {
    case DedektifBrandStatus.boycotted:
      return AppColors.boycottRed;
    case DedektifBrandStatus.suspicious:
      return AppColors.warningYellow;
    case DedektifBrandStatus.clean:
      return AppColors.ecoGreen;
  }
}

Color statusLightColor(DedektifBrandStatus status) {
  switch (status) {
    case DedektifBrandStatus.boycotted:
      return AppColors.boycottRedLight;
    case DedektifBrandStatus.suspicious:
      return AppColors.warningYellowLight;
    case DedektifBrandStatus.clean:
      return AppColors.ecoGreenLight;
  }
}
