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
import '../widgets/brand_logo_preview.dart';
import '../widgets/category_grid.dart';
import '../../data/model/found_brand.dart';
import '../widgets/found_brands_row.dart';
import '../widgets/recent_boycott_brands.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _brandCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _selectedCategory = '';
  DateTime _date = DateTime.now();
  bool _isBoycotted = false;
  String _boycottReason = '';
  String _imageUrl = '';
  List<FoundBrand> _foundBrands = [];
  FoundBrand? _confirmedBrand;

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
    final found = <FoundBrand>[];
    final seenNames = <String>{};

    final boycottState = context.read<BoycottCubit>().state;
    if (boycottState is BoycottLoaded) {
      for (final brand in boycottState.brands) {
        final brandLower = brand.brandName.toLowerCase().trim();
        if (brandLower.length >= 2 && _containsBrandToken(lower, brandLower)) {
          if (seenNames.add(brandLower)) {
            found.add(FoundBrand(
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

    final dedektifState = context.read<BoycottDedektifCubit>().state;
    if (dedektifState is BoycottDedektifLoaded) {
      for (final brand in dedektifState.brands) {
        final brandLower = brand.brandName.toLowerCase().trim();
        if (brandLower.length >= 2 && _containsBrandToken(lower, brandLower)) {
          if (seenNames.add(brandLower)) {
            found.add(FoundBrand(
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

    found.sort((a, b) {
      if (a.isBoycotted != b.isBoycotted) return a.isBoycotted ? -1 : 1;
      return b.brandName.length.compareTo(a.brandName.length);
    });

    FoundBrand? auto;
    if (found.length == 1) auto = found.first;

    setState(() {
      _foundBrands = found;
      _confirmedBrand = auto;
      _applyBrand(auto);
    });
  }

  bool _containsBrandToken(String input, String brandLower) {
    if (!input.contains(brandLower)) return false;
    final idx = input.indexOf(brandLower);
    final before = idx == 0 ? true : !input[idx - 1].contains(RegExp(r'[a-zA-ZğüşıöçĞÜŞİÖÇ]'));
    final end = idx + brandLower.length;
    final after = end >= input.length ? true : !input[end].contains(RegExp(r'[a-zA-ZğüşıöçĞÜŞİÖÇ]'));
    return before && after;
  }

  void _confirmBrand(FoundBrand brand) {
    setState(() {
      _confirmedBrand = brand;
      _applyBrand(brand);
    });
  }

  void _applyBrand(FoundBrand? brand) {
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
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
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
              const SizedBox(height: 16),
              const RecentBoycottBrands(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildBrandInput(),
                    if (_foundBrands.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      FoundBrandsRow(
                        brands: _foundBrands,
                        confirmed: _confirmedBrand,
                        onConfirm: _confirmBrand,
                      ),
                    ],
                    if (_confirmedBrand != null &&
                        _confirmedBrand!.imageUrl.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      BrandLogoPreview(brand: _confirmedBrand!),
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
                      onSelect: (c) => setState(() => _selectedCategory = c),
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
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
