import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class GoalForm extends StatelessWidget {
  final TextEditingController ctrl;
  final String selected;
  final List<(String, String)> goals;
  final ValueChanged<String> onSelect;
  final VoidCallback onSubmit;
  final double actualMonthlyExpenses;
  final double monthlyIncome;
  final double targetExpenses;
  final bool profileLoaded;
  final int aiCooldownSeconds;
  final int dailyRemaining;
  final int dailyCap;
  final VoidCallback? onWatchAd;
  final int adWatchesRemaining;
  final int adWatchDailyLimit;
  final int adWatchCooldownSeconds;

  const GoalForm({
    super.key,
    required this.ctrl,
    required this.selected,
    required this.goals,
    required this.onSelect,
    required this.onSubmit,
    required this.actualMonthlyExpenses,
    required this.monthlyIncome,
    required this.targetExpenses,
    this.profileLoaded = false,
    this.aiCooldownSeconds = 0,
    this.dailyRemaining = 5,
    this.dailyCap = 5,
    this.onWatchAd,
    this.adWatchesRemaining = 3,
    this.adWatchDailyLimit = 3,
    this.adWatchCooldownSeconds = 0,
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
          _CategoryGrid(goals: goals, selected: selected, onSelect: onSelect),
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
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.boycottRedLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 12, color: AppColors.boycottRed),
                      SizedBox(width: 4),
                      Text('Profil bulunamadı',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.boycottRed,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoChip(
            icon: Icons.payments_outlined,
            label: 'Aylık Net Gelir',
            value: monthlyIncome > 0
                ? '${monthlyIncome.toStringAsFixed(0)} ₺'
                : '—',
            color: monthlyIncome > 0 ? AppColors.accent : AppColors.hint,
            bgColor: AppColors.accentLight,
          ),
          const SizedBox(height: 8),
          _InfoChip(
            icon: Icons.flag_outlined,
            label: 'Hedef Aylık Harcama',
            value: targetExpenses > 0
                ? '${targetExpenses.toStringAsFixed(0)} ₺'
                : '—',
            color: targetExpenses > 0 ? AppColors.accent : AppColors.hint,
            bgColor: AppColors.accentLight,
          ),
          const SizedBox(height: 8),
          _InfoChip(
            icon: Icons.receipt_long_outlined,
            label: 'Bu Ayki Gerçek Harcama',
            value: '${actualMonthlyExpenses.toStringAsFixed(0)} ₺',
            color: actualMonthlyExpenses == 0
                ? AppColors.hint
                : AppColors.accent,
            bgColor: AppColors.accentLight,
          ),
          const SizedBox(height: 16),
          _DailyQuotaBar(
            remaining: dailyRemaining,
            cap: dailyCap,
            onWatchAd: onWatchAd,
            adWatchesRemaining: adWatchesRemaining,
            adWatchDailyLimit: adWatchDailyLimit,
            adWatchCooldownSeconds: adWatchCooldownSeconds,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSubmit,
              icon: const Icon(Icons.auto_awesome_rounded, size: 16),
              label: Text(aiCooldownSeconds > 0
                  ? 'AI ile Analiz Et ($aiCooldownSeconds sn)'
                  : 'AI ile Analiz Et'),
            ),
          ),
          if (aiCooldownSeconds > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.timer_outlined,
                    size: 14, color: AppColors.hint),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'AI kontrolü sık yapılamaz: bir sonraki kontrol $aiCooldownSeconds saniye sonra yapılabilir. Hedefinizi girmeye devam edebilirsiniz.',
                    style: const TextStyle(fontSize: 11, color: AppColors.hint),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final List<(String, String)> goals;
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
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.1,
      ),
      itemCount: goals.length,
      itemBuilder: (_, i) {
        final (emoji, label) = goals[i];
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
                Text(emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.surface : AppColors.secondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DailyQuotaBar extends StatelessWidget {
  final int remaining;
  final int cap;
  final VoidCallback? onWatchAd;
  final int adWatchesRemaining;
  final int adWatchDailyLimit;
  final int adWatchCooldownSeconds;

  const _DailyQuotaBar({
    required this.remaining,
    required this.cap,
    required this.onWatchAd,
    required this.adWatchesRemaining,
    required this.adWatchDailyLimit,
    required this.adWatchCooldownSeconds,
  });

  String _formatHms(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (hours > 0) return '$hours sa $minutes dk';
    if (minutes > 0) return '$minutes dk';
    return '${totalSeconds % 60} sn';
  }

  @override
  Widget build(BuildContext context) {
    final bool isOut = remaining <= 0;
    final bool adOnCooldown = adWatchCooldownSeconds > 0;
    final bool adExhausted = adWatchesRemaining <= 0;
    final bool canWatchAd = !adOnCooldown && !adExhausted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isOut ? AppColors.boycottRedLight : AppColors.accentLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.bolt_rounded,
                size: 18,
                color: isOut ? AppColors.boycottRed : AppColors.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isOut
                      ? 'Bugünlük AI hakkınız bitti'
                      : 'Bugün kalan AI hakkınız: $remaining/$cap',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isOut ? AppColors.boycottRed : AppColors.secondary,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: canWatchAd ? onWatchAd : null,
                icon: const Icon(Icons.smart_display_rounded, size: 16),
                label: const Text('+5 için reklam izle',
                    style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 26),
            child: Text(
              adOnCooldown
                  ? 'Sonraki reklam hakkı ${_formatHms(adWatchCooldownSeconds)} sonra'
                  : adExhausted
                      ? 'Bugünkü reklam izleme hakkınız ($adWatchDailyLimit) doldu'
                      : 'Reklam izleme hakkı: $adWatchesRemaining/$adWatchDailyLimit',
              style: const TextStyle(fontSize: 10.5, color: AppColors.hint),
            ),
          ),
        ],
      ),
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
                    fontSize: 14, color: AppColors.secondary)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
        ],
      ),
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
