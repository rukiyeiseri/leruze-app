import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../activity/presentation/pages/activity_page.dart';
import '../../../harcama/data/model/expense_model.dart';

class BoycottWarningSection extends StatelessWidget {
  final List<Expense> boycottExpenses;
  const BoycottWarningSection({super.key, required this.boycottExpenses});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00', 'tr_TR');
    final first = boycottExpenses.first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Boykot Uyarıları',
                    style: Theme.of(context).textTheme.headlineMedium),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.boycottRedLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${boycottExpenses.length} KRİTİK UYARI',
                    style: const TextStyle(
                      color: AppColors.boycottRed,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 18, color: AppColors.boycottRed),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(first.brandName,
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      Text('₺${fmt.format(first.amount)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'KRİTİK UYARI',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.boycottRed,
                        letterSpacing: 0.5),
                  ),
                  if (first.boycottReason.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      first.boycottReason,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondary,
                          height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _AlternativesSection(),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ActivityPage()),
                    ),
                    child: const Text('MARKALARI İNCELE'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      side: const BorderSide(color: AppColors.divider),
                    ),
                    child: const Text(
                      'YOKSAY',
                      style: TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AlternativesSection extends StatelessWidget {
  const _AlternativesSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome_rounded,
                  size: 14, color: AppColors.ecoGreen),
              SizedBox(width: 6),
              Text(
                'AI ALTERNATİF ÖNERİLERİ',
                style: TextStyle(
                  color: AppColors.ecoGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _AlternativeItem(
            name: 'EcoWear Collective',
            description: '%100 Geri Dönüştürülmüş Pamuk • Etik Üretim',
          ),
          const SizedBox(height: 8),
          const _AlternativeItem(
            name: 'Local Linen Art',
            description: 'Sıfır Karbon Lojistik • Yerel İş Gücü',
          ),
        ],
      ),
    );
  }
}

class _AlternativeItem extends StatelessWidget {
  final String name;
  final String description;
  const _AlternativeItem({required this.name, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1B2E),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        color: AppColors.surface,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                Text(description,
                    style:
                        const TextStyle(color: AppColors.onPrimaryMuted, fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.onPrimaryMuted, size: 18),
        ],
      ),
    );
  }
}
