import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:leruze/features/boykot/data/model/boycott_brand_model.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../boykot/logic/boycott_cubit.dart';
import '../../../boykot/logic/boycott_state.dart';
import '../../../boykot_dedektif/data/model/boycott_dedektif_brand_model.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_cubit.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_state.dart';
import '../../../boykot_dedektif/presentation/pages/boycott_dedektif_detail_page.dart';
import '../../../harcama/data/model/expense_model.dart';
import '../../../promise/data/model/promise_model.dart';
import '../../../promise/logic/promise_cubit.dart';
import '../../../promise/logic/promise_state.dart';

class BoycottWarningSection extends StatelessWidget {
  final List<Expense> boycottExpenses;
  const BoycottWarningSection({super.key, required this.boycottExpenses});

  @override
  Widget build(BuildContext context) {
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
            // ── Başlık ──────────────────────────────────────────────────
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
                    '${boycottExpenses.length} UYARI',
                    style: const TextStyle(
                      color: AppColors.boycottRed,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Aşağıdaki harcamalarınız boykot listesindeki markalardan.',
              style: TextStyle(fontSize: 12, color: AppColors.secondary),
            ),
            const SizedBox(height: 14),

            // ── Boykotlu harcama listesi ─────────────────────────────────
            ...boycottExpenses.map(
              (e) => _BoycottExpenseItem(expense: e),
            ),

            const SizedBox(height: 14),

            // ── Söz ver butonu ───────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _showPromiseDialog(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  side: const BorderSide(color: AppColors.ecoGreen),
                ),
                child: const Text(
                  'SÖZ VERİYORUM',
                  style: TextStyle(
                      color: AppColors.ecoGreen,
                      fontWeight: FontWeight.w700,
                      fontSize: 13),
                ),
              ),
            ),

            // ── Verilen sözler ───────────────────────────────────────────
            const _PromisesSection(),
          ],
        ),
      ),
    );
  }

  void _showPromiseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _PromiseDialog(boycottExpenses: boycottExpenses),
    );
  }
}

// ── Tıklanabilir tekil boykot harcama kartı ──────────────────────────────────

class _BoycottExpenseItem extends StatelessWidget {
  final Expense expense;
  const _BoycottExpenseItem({required this.expense});

  void _navigateToDetail(BuildContext context) {
    final dedektifState = context.read<BoycottDedektifCubit>().state;
    final boycottState  = context.read<BoycottCubit>().state;

    // ── Boykot.co nedeni: kaynaktan canlı lookup ──────────────────────────
    // expense.boycottReason'a güvenmiyoruz; hangi kaynaktan geldiği belli değil.
    String? coReason;
    if (boycottState is BoycottLoaded) {
      final coBrand = _findBoycottCoBrand(expense.brandName, boycottState.brands);
      if (coBrand != null && coBrand.reason.isNotEmpty) {
        coReason = coBrand.reason;
      }
    }

    // ── Dedektif kartı ────────────────────────────────────────────────────
    BoycottDedektifBrand brand;

    if (dedektifState is BoycottDedektifLoaded) {
      final found = _findBrand(expense.brandName, dedektifState.brands);

      if (found != null) {
        final statusOverride = expense.isBoycotted &&
                found.status == DedektifBrandStatus.clean
            ? DedektifBrandStatus.boycotted
            : null;
        brand = found.copyWith(
          status: statusOverride,
          imageUrl: found.imageUrl.isEmpty && expense.imageUrl.isNotEmpty
              ? expense.imageUrl
              : null,
        );
      } else {
        brand = _syntheticBrand(expense);
      }
    } else {
      brand = _syntheticBrand(expense);
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BoycottDedektifDetailPage(
          brand: brand,
          boycottCoReason: coReason,
        ),
      ),
    );
  }

  static BoycottBrand? _findBoycottCoBrand(
      String brandName, List<BoycottBrand> brands) {
    final q = brandName.toLowerCase().trim();
    for (final b in brands) {
      if (b.brandName.toLowerCase().trim() == q) return b;
    }
    if (q.length >= 4) {
      for (final b in brands) {
        final n = b.brandName.toLowerCase().trim();
        if (n.contains(q) || q.contains(n)) return b;
      }
    }
    return null;
  }

  /// Dedektif verisi olmadan yalnızca harcama bilgisinden oluşturulan kart.
  // Sentetik brand: reason burada boş, boycottCoReason ayrıca geçirilecek.
  static BoycottDedektifBrand _syntheticBrand(Expense expense) =>
      BoycottDedektifBrand(
        category: expense.category,
        brandName: expense.brandName,
        parentCompany: null,
        status: expense.isBoycotted
            ? DedektifBrandStatus.boycotted
            : DedektifBrandStatus.clean,
        brandUrl: '',
        imageUrl: expense.imageUrl,
        reason: '',
        alternatives: const [],
        alternativeImages: const [],
      );

  /// Kesin + substring eşleşme; yanlış marka dönmemek için kelime bazlı fuzzy yok.
  static BoycottDedektifBrand? _findBrand(
      String brandName, List<BoycottDedektifBrand> brands) {
    final q = brandName.toLowerCase().trim();
    // 1. Tam eşleşme
    for (final b in brands) {
      if (b.brandName.toLowerCase().trim() == q) return b;
    }
    // 2. Substring — her iki yönde, en az 4 karakter
    if (q.length >= 4) {
      for (final b in brands) {
        final n = b.brandName.toLowerCase().trim();
        if (n == q) return b;
        if (n.length >= 4 && (n.contains(q) || q.contains(n))) return b;
      }
    }
    // Kelime bazlı fuzzy kasıtlı olarak KALDIRILDI — yanlış eşleşmeye yol açıyor.
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00', 'tr_TR');
    final dateFmt = DateFormat('d MMM', 'tr_TR');

    return GestureDetector(
      onTap: () => _navigateToDetail(context),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.boycottRedLight),
          ),
          child: Row(
            children: [
              // Logo
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                ),
                clipBehavior: Clip.antiAlias,
                child: expense.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: expense.imageUrl,
                        fit: BoxFit.contain,
                        errorWidget: (_, __, ___) =>
                            _Initials(text: expense.initials),
                      )
                    : _Initials(text: expense.initials),
              ),
              const SizedBox(width: 10),
              // İçerik
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 13, color: AppColors.boycottRed),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            expense.brandName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (expense.boycottReason.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        expense.boycottReason,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.secondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Tutar + tarih
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₺${fmt.format(expense.amount)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    dateFmt.format(expense.date),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.secondary),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded,
                  size: 16, color: AppColors.hint),
            ],
          ),
        ),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  final String text;
  const _Initials({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}

// ── Söz verme dialogu ─────────────────────────────────────────────────────────

class _PromiseDialog extends StatelessWidget {
  final List<Expense> boycottExpenses;
  const _PromiseDialog({required this.boycottExpenses});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.ecoGreenLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.handshake_rounded,
                  size: 34, color: AppColors.ecoGreen),
            ),
            const SizedBox(height: 20),
            const Text(
              'Sözünüz Kaydedildi!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Bu markalardan bir daha alışveriş yapmayacağınıza söz veriyorsunuz. Bilinçli tüketim dünyayı değiştirir!',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.secondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              '🤝 Her bilinçli seçim fark yaratır.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.ecoGreen,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ecoGreen,
                  foregroundColor: AppColors.surface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  final cubit = context.read<PromiseCubit>();
                  for (final e in boycottExpenses) {
                    cubit.addPromise(e.brandName);
                  }
                  Navigator.pop(context);
                },
                child: const Text(
                  'SÖZ VERİYORUM!',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Verilen sözler listesi ────────────────────────────────────────────────────

class _PromisesSection extends StatelessWidget {
  const _PromisesSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PromiseCubit, PromiseState>(
      builder: (context, state) {
        if (state is! PromiseLoaded || state.promises.isEmpty) {
          return const SizedBox.shrink();
        }

        final promises = state.promises;
        final kept = promises.where((p) => p.isKept).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.handshake_rounded,
                    size: 15, color: AppColors.ecoGreen),
                const SizedBox(width: 6),
                Text(
                  'Verilen Sözler',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.primary),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.ecoGreenLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$kept/${promises.length} tutuldu',
                    style: const TextStyle(
                      color: AppColors.ecoGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...promises.map((p) => _PromiseRow(promise: p)),
          ],
        );
      },
    );
  }
}

class _PromiseRow extends StatelessWidget {
  final Promise promise;
  const _PromiseRow({required this.promise});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMM yyyy', 'tr_TR');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () =>
                context.read<PromiseCubit>().setKept(promise.id, !promise.isKept),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: promise.isKept ? AppColors.ecoGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: promise.isKept
                      ? AppColors.ecoGreen
                      : AppColors.secondary,
                  width: 1.5,
                ),
              ),
              child: promise.isKept
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promise.brandName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: promise.isKept
                        ? AppColors.secondary
                        : AppColors.primary,
                    decoration: promise.isKept
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                Text(
                  dateFmt.format(promise.createdAt),
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.secondary),
                ),
              ],
            ),
          ),
          Text(
            promise.isKept ? 'Tutuldu ✓' : 'Beklemede',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color:
                  promise.isKept ? AppColors.ecoGreen : AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}
