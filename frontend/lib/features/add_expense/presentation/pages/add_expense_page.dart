import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/future_vision_banner.dart';
import '../../../boykot/logic/boycott_cubit.dart';
import '../../../boykot/logic/boycott_state.dart';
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

class _AddExpensePageState extends State<AddExpensePage> {
  final _brandCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _selectedCategory = '';
  DateTime _date = DateTime.now();
  bool _isBoycotted = false;
  String _boycottReason = '';
  String _imageUrl = '';

  @override
  void dispose() {
    _brandCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _checkBoycott(String brandName) {
    final boycottState = context.read<BoycottCubit>().state;
    if (boycottState is BoycottLoaded) {
      final brand = boycottState.getBrand(brandName);
      setState(() {
        _isBoycotted = brand != null;
        _boycottReason = brand?.reason ?? '';
        _imageUrl = brand?.imageUrl ?? '';
        if (brand != null && _selectedCategory.isEmpty) {
          final matched = AppConstants.categories
              .where((c) =>
                  brand.category.toLowerCase().contains(c.toLowerCase()) ||
                  c.toLowerCase().contains(brand.category.toLowerCase()))
              .firstOrNull;
          if (matched != null) _selectedCategory = matched;
        }
      });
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
    final brand = _brandCtrl.text.trim();
    final amountText = _amountCtrl.text.trim().replaceAll(',', '.');
    final amount = double.tryParse(amountText) ?? 0;

    if (brand.isEmpty || amount <= 0 || _selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen firma adı, tutar ve kategori girin.'),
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
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: FutureVisionBanner(),
              ),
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
        Text('Marka / Firma Adı',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _brandCtrl,
          onChanged: _checkBoycott,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Örn: Zara, H&M, Starbucks...',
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
            prefixIcon: Icon(Icons.attach_money_rounded,
                size: 20, color: AppColors.hint),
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
                    fontSize: 14, color: AppColors.primary)),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.hint),
          ],
        ),
      ),
    );
  }
}
