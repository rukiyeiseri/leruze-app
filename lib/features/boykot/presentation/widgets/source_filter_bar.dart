import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

enum BoycottSourceTab { all, boykotco, dedektif }

class SourceFilterBar extends StatelessWidget {
  final BoycottSourceTab selected;
  final ValueChanged<BoycottSourceTab> onSelect;

  const SourceFilterBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: [
          SourceChip(
            label: 'Tümü',
            isSelected: selected == BoycottSourceTab.all,
            onTap: () => onSelect(BoycottSourceTab.all),
            accentColor: AppColors.accent,
          ),
          const SizedBox(width: 8),
          SourceChip(
            label: 'Boykot.co',
            isSelected: selected == BoycottSourceTab.boykotco,
            onTap: () => onSelect(BoycottSourceTab.boykotco),
            accentColor: AppColors.boycottRed,
          ),
          const SizedBox(width: 8),
          SourceChip(
            label: 'Boykot Dedektif',
            isSelected: selected == BoycottSourceTab.dedektif,
            onTap: () => onSelect(BoycottSourceTab.dedektif),
            accentColor: AppColors.warningYellow,
          ),
        ],
      ),
    );
  }
}

class SourceChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? accentColor;

  const SourceChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.accent;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
