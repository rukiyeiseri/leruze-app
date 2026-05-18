import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../boykot/logic/boycott_cubit.dart';
import '../../../boykot/logic/boycott_state.dart';
import '../../../boykot_dedektif/data/model/boycott_dedektif_brand_model.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_cubit.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_state.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../widgets/add_expense_header.dart';
import '../widgets/boycott_warning_box.dart';
import '../widgets/category_grid.dart';
import '../widgets/recent_boycott_brands.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

// Detected brand from either source
class _FoundBrand {
  final String brandName;
  final bool isBoycotted;
  final String reason;
  final String imageUrl;
  final String category;
  final bool fromDedektif;

  const _FoundBrand({
    required this.brandName,
    required this.isBoycotted,
    required this.reason,
    required this.imageUrl,
    required this.category,
    required this.fromDedektif,
  });
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _brandCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _selectedCategory = '';
  DateTime _date = DateTime.now();
  bool _isBoycotted = false;
  String _boycottReason = '';
  String _imageUrl = '';
  List<_FoundBrand> _foundBrands = [];
  _FoundBrand? _confirmedBrand;

  @override
  void dispose() {
    _brandCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _detectBoycott(String input) {
    if (input.trim().isEmpty) {
      setState(() {
        _isBoycotted = false;
        _boycottReason = '';
        _imageUrl = '';
        _foundBrands = [];
        _confirmedBrand = null;
      });
      return;
    }

    final lower = input.toLowerCase();
    final found = <_FoundBrand>[];
    final seenNames = <String>{};

    // ── Boykot.co source ─────────────────────────────────────────────────────
    final boycottState = context.read<BoycottCubit>().state;
    if (boycottState is BoycottLoaded) {
      for (final brand in boycottState.brands) {
        final brandLower = brand.brandName.toLowerCase().trim();
        if (brandLower.length >= 2 && _containsBrandToken(lower, brandLower)) {
          if (seenNames.add(brandLower)) {
            found.add(_FoundBrand(
              brandName: brand.brandName,
              isBoycotted: true,
              reason: brand.reason,
              imageUrl: brand.imageUrl,
              category: brand.category,
              fromDedektif: false,
            ));
          }
        }
      }
    }

    // ── Boykot Dedektif source ────────────────────────────────────────────────
    final dedektifState = context.read<BoycottDedektifCubit>().state;
    if (dedektifState is BoycottDedektifLoaded) {
      for (final brand in dedektifState.brands) {
        final brandLower = brand.brandName.toLowerCase().trim();
        if (brandLower.length >= 2 && _containsBrandToken(lower, brandLower)) {
          if (seenNames.add(brandLower)) {
            found.add(_FoundBrand(
              brandName: brand.brandName,
              isBoycotted: brand.status == DedektifBrandStatus.boycotted,
              reason: brand.reason,
              imageUrl: brand.imageUrl,
              category: brand.category,
              fromDedektif: true,
            ));
          }
        }
      }
    }

    // Boycotted brands first, then sort by name length desc (more specific first)
    found.sort((a, b) {
      if (a.isBoycotted != b.isBoycotted) {
        return a.isBoycotted ? -1 : 1;
      }
      return b.brandName.length.compareTo(a.brandName.length);
    });

    // Auto-confirm if there's exactly one match
    _FoundBrand? auto;
    if (found.length == 1) {
      auto = found.first;
    }

    setState(() {
      _foundBrands = found;
      _confirmedBrand = auto;
      _applyBrand(auto);
    });
  }

  bool _containsBrandToken(String input, String brandLower) {
    if (!input.contains(brandLower)) return false;
    // Ensure it's at a word boundary (preceded/followed by non-letter or start/end)
    final idx = input.indexOf(brandLower);
    final before = idx == 0 ? true : !input[idx - 1].contains(RegExp(r'[a-zA-ZğüşıöçĞÜŞİÖÇ]'));
    final end = idx + brandLower.length;
    final after = end >= input.length ? true : !input[end].contains(RegExp(r'[a-zA-ZğüşıöçĞÜŞİÖÇ]'));
    return before && after;
  }

  void _confirmBrand(_FoundBrand brand) {
    setState(() {
      _confirmedBrand = brand;
      _applyBrand(brand);
    });
  }

  void _applyBrand(_FoundBrand? brand) {
    if (brand == null) {
      _isBoycotted = false;
      _boycottReason = '';
      _imageUrl = '';
    } else {
      _isBoycotted = brand.isBoycotted;
      _boycottReason = brand.reason;
      _imageUrl = brand.imageUrl;
      if (_selectedCategory.isEmpty && brand.category.isNotEmpty) {
        final matched = AppConstants.categories
            .where((c) =>
                brand.category.toLowerCase().contains(c.toLowerCase()) ||
                c.toLowerCase().contains(brand.category.toLowerCase()))
            .firstOrNull;
        if (matched != null) _selectedCategory = matched;
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _submit() {
    final brand = _confirmedBrand?.brandName ?? _brandCtrl.text.trim();
    final amountText = _amountCtrl.text.trim().replaceAll(',', '.');
    final amount = double.tryParse(amountText) ?? 0;

    if (brand.isEmpty || amount <= 0 || _selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen marka/ürün adı, tutar ve kategori girin.'),
          backgroundColor: AppColors.primary,
        ),
      );
      return;
    }

    context.read<ExpenseCubit>().addExpense(
          brandName: brand,
          amount: amount,
          category: _selectedCategory,
          date: _date,
          isBoycotted: _isBoycotted,
          boycottReason: _boycottReason,
          imageUrl: _imageUrl,
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AddExpenseHeader(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildBrandInput(),
                    if (_foundBrands.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _FoundBrandsRow(
                        brands: _foundBrands,
                        confirmed: _confirmedBrand,
                        onConfirm: _confirmBrand,
                      ),
                    ],
                    if (_isBoycotted) ...[
                      const SizedBox(height: 12),
                      BoycottWarningBox(reason: _boycottReason),
                    ],
                    const SizedBox(height: 16),
                    _buildAmountInput(),
                    const SizedBox(height: 20),
                    Text('Kategori Seçin',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    CategoryGrid(
                      selected: _selectedCategory,
                      onSelect: (c) =>
                          setState(() => _selectedCategory = c),
                    ),
                    const SizedBox(height: 16),
                    _buildDatePicker(context),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Harcama Ekle'),
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
              const RecentBoycottBrands(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Marka + Ürün Adı',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _brandCtrl,
          onChanged: _detectBoycott,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Örn: LCW kumaş pantolon, Zara elbise...',
            prefixIcon: Icon(Icons.storefront_outlined,
                size: 20, color: AppColors.hint),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tutar (₺)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _amountCtrl,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9,\.]')),
          ],
          decoration: const InputDecoration(
            hintText: '0,00',
            prefixText: '₺  ',
            prefixStyle: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.secondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    final fmt = DateFormat('d MMMM yyyy', 'tr_TR');
    return GestureDetector(
      onTap: _selectDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded,
                size: 18, color: AppColors.hint),
            const SizedBox(width: 10),
            Text(fmt.format(_date),
                style: const TextStyle(
                    fontSize: 15, color: AppColors.primary)),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.hint),
          ],
        ),
      ),
    );
  }
}

// ── Detected brand suggestion chips ───────────────────────────────────────────

class _FoundBrandsRow extends StatelessWidget {
  final List<_FoundBrand> brands;
  final _FoundBrand? confirmed;
  final ValueChanged<_FoundBrand> onConfirm;

  const _FoundBrandsRow({
    required this.brands,
    required this.confirmed,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.search_rounded,
                size: 14, color: AppColors.secondary),
            const SizedBox(width: 6),
            Text(
              'Tespit edilen markalar — birini seçin:',
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: brands.map((b) {
            final isConfirmed = confirmed?.brandName == b.brandName;
            final Color borderColor;
            final Color bgColor;
            final Color textColor;

            if (isConfirmed) {
              borderColor = b.isBoycotted
                  ? AppColors.boycottRed
                  : AppColors.warningYellow;
              bgColor = b.isBoycotted
                  ? AppColors.boycottRedLight
                  : AppColors.warningYellowLight;
              textColor = b.isBoycotted
                  ? AppColors.boycottRed
                  : AppColors.warningYellow;
            } else {
              borderColor = AppColors.divider;
              bgColor = AppColors.surface;
              textColor = AppColors.secondary;
            }

            return GestureDetector(
              onTap: () => onConfirm(b),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (b.isBoycotted)
                      Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: Icon(Icons.warning_rounded,
                            size: 13,
                            color: isConfirmed
                                ? AppColors.boycottRed
                                : AppColors.hint),
                      ),
                    Text(
                      b.brandName,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: b.fromDedektif
                            ? AppColors.warningYellowLight
                            : AppColors.boycottRedLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        b.fromDedektif ? 'Dedektif' : 'Boykot.co',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: b.fromDedektif
                              ? AppColors.warningYellow
                              : AppColors.boycottRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
