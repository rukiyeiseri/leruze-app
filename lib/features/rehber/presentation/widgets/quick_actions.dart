import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/guest_guard.dart';
import '../../../auth/auth_service.dart';
import '../../../add_expense/presentation/pages/add_expense_page.dart';
import '../../../boykot/presentation/pages/boycott_list_page.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionBox(
            icon: Icons.add_rounded,
            label: 'Harcama Ekle',
            color: AppColors.accent,
            textColor: AppColors.surface,
            onTap: () {
              if (AuthService.isGuest) {
                GuestGuard.showLoginPrompt(
                  context,
                  featureHint:
                      'Harcamalarınızı kaydetmek ve takip etmek için giriş yapın.',
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddExpensePage()),
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionBox(
            icon: Icons.block_rounded,
            label: 'Boykot Listesi',
            color: AppColors.sectionBoykot,
            textColor: AppColors.primary,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BoycottListPage()),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _ActionBox({
    required this.icon,
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: textColor, size: 22),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
