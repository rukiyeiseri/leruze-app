import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    (Icons.grid_view_rounded, 'Panel'),
    (Icons.receipt_long_rounded, 'Aktivite'),
    (Icons.calendar_month_rounded, 'Takvim'),
    (Icons.eco_rounded, 'Rehber'),
  ];

  // Her sekme kendi canlı rengini taşır
  static const _sectionColors = [
    AppColors.sectionPanel,    // 0 Panel    → #6F6DE8 mor
    AppColors.sectionAktivite, // 1 Aktivite → #79F2FF cyan
    AppColors.sectionTakvim,   // 2 Takvim   → #FFD996 altın
    AppColors.sectionRehber,   // 3 Rehber   → #9FF3BE nane
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              final (icon, label) = _items[i];
              return _NavItem(
                icon: icon,
                label: label,
                isSelected: currentIndex == i,
                sectionColor: _sectionColors[i],
                onTap: () => onTap(i),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color sectionColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.sectionColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 18 : 14,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: isSelected ? sectionColor : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              // Açık renkler üzerinde koyu metin, sadece mor için beyaz
              color: isSelected
                  ? (sectionColor == AppColors.sectionPanel
                      ? AppColors.surface
                      : AppColors.primary)
                  : AppColors.hint,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: sectionColor == AppColors.sectionPanel
                      ? AppColors.surface
                      : AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
