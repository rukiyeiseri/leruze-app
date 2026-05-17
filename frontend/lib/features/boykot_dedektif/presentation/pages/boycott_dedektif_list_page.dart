import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../data/model/boycott_dedektif_brand_model.dart';
import '../../data/services/boycott_dedektif_service.dart';
import '../../logic/boycott_dedektif_cubit.dart';
import '../../logic/boycott_dedektif_state.dart';
import '../widgets/dedektif_brand_card.dart';
import '../widgets/dedektif_list_header.dart';
import '../widgets/dedektif_status_filter.dart';
import 'boycott_dedektif_detail_page.dart';

class BoycottDedektifListPage extends StatelessWidget {
  const BoycottDedektifListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BoycottDedektifCubit()..loadBrands(),
      child: const _DedektifListView(),
    );
  }
}

class _DedektifListView extends StatefulWidget {
  const _DedektifListView();

  @override
  State<_DedektifListView> createState() => _DedektifListViewState();
}

class _DedektifListViewState extends State<_DedektifListView> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Tümü';
  DedektifStatusFilter _statusFilter = DedektifStatusFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<BoycottDedektifBrand> _filter(List<BoycottDedektifBrand> brands) {
    var result = brands;

    if (_statusFilter != DedektifStatusFilter.all) {
      final targetStatus = switch (_statusFilter) {
        DedektifStatusFilter.boycotted => DedektifBrandStatus.boycotted,
        DedektifStatusFilter.suspicious => DedektifBrandStatus.suspicious,
        DedektifStatusFilter.clean => DedektifBrandStatus.clean,
        DedektifStatusFilter.all => DedektifBrandStatus.boycotted,
      };
      result = result.where((b) => b.status == targetStatus).toList();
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
              (b.parentCompany?.toLowerCase().contains(lower) ?? false))
          .toList();
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<BoycottDedektifCubit, BoycottDedektifState>(
        builder: (context, state) {
          if (state is BoycottDedektifLoading ||
              state is BoycottDedektifInitial) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is BoycottDedektifError) {
            return Center(child: Text(state.message));
          }
          if (state is! BoycottDedektifLoaded) return const SizedBox.shrink();

          final service = BoycottDedektifService();
          final allCategories = service.extractCategories(state.brands);
          final filtered = _filter(state.brands);

          return SafeArea(
            child: Column(
              children: [
                DedektifListHeader(
                  total: filtered.length,
                  searchCtrl: _searchCtrl,
                  onSearch: (v) => setState(() => _searchQuery = v),
                  onBack: () => Navigator.pop(context),
                ),
                DedektifStatusFilterBar(
                  selected: _statusFilter,
                  onSelect: (f) => setState(() => _statusFilter = f),
                ),
                _CategoryFilterBar(
                  categories: allCategories,
                  selected: _selectedCategory,
                  onSelect: (c) => setState(() => _selectedCategory = c),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const _EmptyScreen()
                      : ListView.builder(
                          padding:
                              const EdgeInsets.only(top: 8, bottom: 24),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => DedektifBrandCard(
                            brand: filtered[i],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BoycottDedektifDetailPage(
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

class _CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelect;

  const _CategoryFilterBar({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: categories
            .map((c) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => onSelect(c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: selected == c
                            ? AppColors.primary
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected == c
                              ? AppColors.primary
                              : AppColors.divider,
                        ),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(
                          color: selected == c
                              ? AppColors.surface
                              : AppColors.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _EmptyScreen extends StatelessWidget {
  const _EmptyScreen();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded,
              size: 48, color: AppColors.hint),
          const SizedBox(height: 12),
          Text('Sonuç bulunamadı',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          const Text('Farklı bir arama terimi deneyin.',
              style: TextStyle(color: AppColors.secondary, fontSize: 13)),
        ],
      ),
    );
  }
}
