import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_brand_model.dart';
import '../../logic/boycott_cubit.dart';
import '../../logic/boycott_state.dart';
import '../widgets/boycott_brand_card.dart';
import '../widgets/boycott_empty_screen.dart';
import '../widgets/boycott_list_header.dart';
import '../widgets/category_filter_bar.dart';
import 'boycott_brand_detail_page.dart';

enum _ListMode { recent, all }

class BoycottListPage extends StatefulWidget {
  final _ListMode mode;

  const BoycottListPage({super.key, this.mode = _ListMode.all});

  const BoycottListPage.recent({super.key}) : mode = _ListMode.recent;

  @override
  State<BoycottListPage> createState() => _BoycottListPageState();
}

class _BoycottListPageState extends State<BoycottListPage> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Tümü';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<BoycottBrand> _filter(List<BoycottBrand> brands) {
    var result = brands;
    if (widget.mode == _ListMode.recent) {
      result = result.take(20).toList();
    }
    if (_selectedCategory != 'Tümü') {
      result = result.where((b) => b.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final lower = _searchQuery.toLowerCase();
      result = result
          .where((b) =>
              b.brandName.toLowerCase().contains(lower) ||
              b.category.toLowerCase().contains(lower) ||
              b.shortDescription.toLowerCase().contains(lower))
          .toList();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<BoycottCubit, BoycottState>(
        builder: (context, state) {
          if (state is BoycottLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is BoycottError) {
            return Center(child: Text(state.message));
          }
          if (state is! BoycottLoaded) return const SizedBox.shrink();

          final allCategories = [
            'Tümü',
            ...{...state.brands.map((b) => b.category)}..toList()
          ];
          final filtered = _filter(state.brands);
          final title = widget.mode == _ListMode.recent
              ? 'Son Boykot Markalar'
              : 'Tüm Boykot Listesi';

          return SafeArea(
            child: Column(
              children: [
                BoycottListHeader(
                  title: title,
                  total: filtered.length,
                  searchCtrl: _searchCtrl,
                  onSearch: (v) => setState(() => _searchQuery = v),
                  onBack: () => Navigator.pop(context),
                ),
                CategoryFilterBar(
                  categories: allCategories,
                  selected: _selectedCategory,
                  onSelect: (c) => setState(() => _selectedCategory = c),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const BoycottEmptyScreen()
                      : ListView.builder(
                          padding:
                              const EdgeInsets.only(top: 8, bottom: 24),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => BoycottBrandCard(
                            brand: filtered[i],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BoycottBrandDetailPage(
                                    brand: filtered[i]),
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
