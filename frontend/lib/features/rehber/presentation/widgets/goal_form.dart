import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/themes/app_theme.dart';

class GoalForm extends StatelessWidget {
  final TextEditingController ctrl;
  final TextEditingController incomeCtrl;
  /// Hedef harcama — profil sayfasından geldiyse baştan dolu olur.
  final TextEditingController targetExpensesCtrl;
  final String selected;
  final List<(IconData, String)> goals;
  final ValueChanged<String> onSelect;
  final VoidCallback onSubmit;
  /// ExpenseCubit'ten gelen bu ayki gerçek harcama.
  final double actualMonthlyExpenses;
  /// Profil verisi yüklenip yüklenmediği.
  final bool profileLoaded;

  const GoalForm({
    super.key,
    required this.ctrl,
    required this.incomeCtrl,
    required this.targetExpensesCtrl,
    required this.selected,
    required this.goals,
    required this.onSelect,
    required this.onSubmit,
    required this.actualMonthlyExpenses,
    this.profileLoaded = false,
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
              hintText: 'Örn: iPhone 16 Pro, Renault Clio, İstanbul Tatili',
            ),
          ),
          const SizedBox(height: 16),
          Text('Kategori Seçin',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          _CategoryGrid(
            goals: goals,
            selected: selected,
            onSelect: onSelect,
          ),
          const SizedBox(height: 20),
          _SectionDivider(),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Finansal Durum',
                  style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              if (profileLoaded)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.ecoGreenLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle_outline_rounded,
                          size: 12, color: AppColors.ecoGreen),
                      SizedBox(width: 4),
                      Text('Profilden yüklendi',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.ecoGreen,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Gerçek harcama — uygulamadan otomatik geliyor
          _InfoChip(
            icon: Icons.receipt_long_outlined,
            label: 'Bu Ayki Gerçek Harcama',
            value: '${actualMonthlyExpenses.toStringAsFixed(0)} ₺',
            color: actualMonthlyExpenses == 0
                ? AppColors.hint
                : AppColors.accent,
            bgColor: AppColors.accentLight,
          ),
          const SizedBox(height: 10),

          _MoneyField(
            controller: incomeCtrl,
            label: 'Aylık Net Gelir',
            hint: 'Örn: 50000',
            icon: Icons.trending_up_rounded,
          ),
          const SizedBox(height: 10),
          _MoneyField(
            controller: targetExpensesCtrl,
            label: 'Hedef Aylık Harcama',
            hint: 'Kayıt sırasında belirlenen tutar',
            icon: Icons.flag_outlined,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSubmit,
              icon: const Icon(Icons.auto_awesome_rounded, size: 16),
              label: const Text('AI ile Analiz Et'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final List<(IconData, String)> goals;
  final String selected;
  final ValueChanged<String> onSelect;

  const _CategoryGrid({
    required this.goals,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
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
              color: isSelected ? AppColors.primary : AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: isSelected ? null : Border.all(color: AppColors.divider),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon,
                    size: 22,
                    color: isSelected ? AppColors.surface : AppColors.primary),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.surface : AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color bgColor;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.secondary)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
        ],
      ),
    );
  }
}

class _MoneyField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;

  const _MoneyField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.secondary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
          ],
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 18, color: AppColors.hint),
            suffixText: '₺',
            suffixStyle: const TextStyle(
                color: AppColors.secondary, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _SectionDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.divider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'AI analizi için',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 11),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.divider)),
      ],
    );
  }
}
