import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class GoalForm extends StatelessWidget {
  final TextEditingController ctrl;
  final String selected;
  final List<(IconData, String)> goals;
  final ValueChanged<String> onSelect;
  final VoidCallback onSubmit;

  const GoalForm({
    super.key,
    required this.ctrl,
    required this.selected,
    required this.goals,
    required this.onSelect,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hedef Adı', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: ctrl,
            decoration: const InputDecoration(
              hintText: 'Örn: Hayalimdeki Ev',
            ),
          ),
          const SizedBox(height: 16),
          Text('Kategori Seçin',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.05,
            ),
            itemCount: goals.length,
            itemBuilder: (_, i) {
              final (icon, label) = goals[i];
              final isSelected = selected == label;
              return GestureDetector(
                onTap: () => onSelect(label),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: isSelected
                        ? null
                        : Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon,
                          size: 22,
                          color: isSelected
                              ? AppColors.surface
                              : AppColors.primary),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.surface
                              : AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onSubmit,
              child: const Text('Hedefi Oluştur'),
            ),
          ),
        ],
      ),
    );
  }
}
