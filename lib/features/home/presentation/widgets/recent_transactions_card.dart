import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../activity/presentation/pages/activity_page.dart';
import '../../../boykot/logic/boycott_cubit.dart';
import '../../../boykot/logic/boycott_state.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_cubit.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_state.dart';
import '../../../harcama/data/model/expense_model.dart';
import '../../../harcama/logic/expense_state.dart';

class RecentTransactionsCard extends StatelessWidget {
  final ExpenseLoaded state;
  const RecentTransactionsCard({super.key, required this.state});

  /// JSON datasından brand image URL'i bul; önce dedektif, sonra boykotco.
  String? _resolveImageUrl(BuildContext context, Expense expense) {
    if (expense.imageUrl.isNotEmpty) return expense.imageUrl;

    final lower = expense.brandName.toLowerCase().trim();

    final dedektifState = context.read<BoycottDedektifCubit>().state;
    if (dedektifState is BoycottDedektifLoaded) {
      for (final b in dedektifState.brands) {
        if (b.brandName.toLowerCase().trim() == lower && b.imageUrl.isNotEmpty) {
          return b.imageUrl;
        }
      }
    }

    final boykotcoState = context.read<BoycottCubit>().state;
    if (boykotcoState is BoycottLoaded) {
      for (final b in boykotcoState.brands) {
        if (b.brandName.toLowerCase().trim() == lower && b.imageUrl.isNotEmpty) {
          return b.imageUrl;
        }
      }
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final recent  = state.expenses.take(3).toList();
    final fmt     = NumberFormat('#,##0.00', 'tr_TR');
    final dateFmt = DateFormat('d MMMM, HH:mm', 'tr_TR');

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
            Text('Son İşlemler',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            ...recent.map((e) {
              final imageUrl = _resolveImageUrl(context, e);
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  children: [
                    _BrandAvatar(
                      imageUrl: imageUrl,
                      initials: e.initials,
                      isBoycotted: e.isBoycotted,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.brandName,
                              style: Theme.of(context).textTheme.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text(dateFmt.format(e.date),
                              style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('₺${fmt.format(e.amount)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        if (e.isBoycotted)
                          const Text('Boykot',
                              style: TextStyle(
                                  fontSize: 11, color: AppColors.boycottRed)),
                      ],
                    ),
                  ],
                ),
              );
            }),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActivityPage()),
              ),
              child: const Text(
                'Tümünü Gör →',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandAvatar extends StatelessWidget {
  final String? imageUrl;
  final String initials;
  final bool isBoycotted;

  const _BrandAvatar({
    required this.imageUrl,
    required this.initials,
    required this.isBoycotted,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isBoycotted
        ? AppColors.boycottRedLight
        : AppColors.background;
    final textColor = isBoycotted
        ? AppColors.boycottRed
        : AppColors.primary;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CachedNetworkImage(
          imageUrl: imageUrl!,
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          placeholder: (_, __) => _InitialsBox(
              initials: initials, bg: bgColor, color: textColor),
          errorWidget: (_, __, ___) => _InitialsBox(
              initials: initials, bg: bgColor, color: textColor),
        ),
      );
    }

    return _InitialsBox(initials: initials, bg: bgColor, color: textColor);
  }
}

class _InitialsBox extends StatelessWidget {
  final String initials;
  final Color bg;
  final Color color;
  const _InitialsBox(
      {required this.initials, required this.bg, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(initials,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color)),
      ),
    );
  }
}
