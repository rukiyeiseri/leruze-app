import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leruze/features/boykot_dedektif/presentation/widgets/dedektif_brand_card.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../boykot_dedektif/data/model/boycott_dedektif_brand_model.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_cubit.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_state.dart';
import '../../../boykot_dedektif/presentation/pages/boycott_dedektif_detail_page.dart';
import '../../../boykot_dedektif/presentation/widgets/dedektif_status_filter.dart';
import '../../data/model/boycott_brand_model.dart';
import '../../logic/boycott_cubit.dart';
import '../../logic/boycott_state.dart';
import '../widgets/boycott_all_tab.dart';
import '../widgets/boycott_brand_card.dart';
import '../widgets/boycott_chip_bar.dart';
import '../widgets/boycott_empty_screen.dart';
import '../widgets/boycott_list_header.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/source_filter_bar.dart';
import 'boycott_brand_detail_page.dart';

class BoycottListPage extends StatelessWidget {
  const BoycottListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _BoycottListView();
  }
}

class _BoycottListView extends StatefulWidget {
  const _BoycottListView();

  @override
  State<_BoycottListView> createState() => _BoycottListViewState();
}

class _BoycottListViewState extends State<_BoycottListView> {
  BoycottSourceTab _source = BoycottSourceTab.all;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _boykotcoCategory = 'Tümü';
  String _dedektifCategory = 'Tümü';
  DedektifStatusFilter _dedektifStatus = DedektifStatusFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<BoycottBrand> _filterBoykotco(List<BoycottBrand> brands) {
    var result = brands;
    if (_boykotcoCategory != 'Tümü') {
      result = result.where((b) => b.category == _boykotcoCategory).toList();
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

  List<BoycottDedektifBrand> _filterDedektif(
      List<BoycottDedektifBrand> brands) {
    var result = brands;
    if (_dedektifStatus != DedektifStatusFilter.all) {
      final targetStatus = switch (_dedektifStatus) {
        DedektifStatusFilter.boycotted => DedektifBrandStatus.boycotted,
        DedektifStatusFilter.suspicious => DedektifBrandStatus.suspicious,
        DedektifStatusFilter.clean => DedektifBrandStatus.clean,
        DedektifStatusFilter.all => DedektifBrandStatus.boycotted,
      };
      result = result.where((b) => b.status == targetStatus).toList();
    }
    if (_dedektifCategory != 'Tümü') {
      result = result.where((b) => b.category == _dedektifCategory).toList();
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

  List<String> _dedektifCategories(List<BoycottDedektifBrand> brands) {
    final cats = brands.map((b) => b.category).toSet().toList()..sort();
    return ['Tümü', ...cats];
  }

  String get _sourceTitle => switch (_source) {
        BoycottSourceTab.all => 'Tüm Boykot Listesi',
        BoycottSourceTab.boykotco => 'Boykot.co',
        BoycottSourceTab.dedektif => 'Boykot Dedektif',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<BoycottCubit, BoycottState>(
        builder: (context, boykotcoState) {
          return BlocBuilder<BoycottDedektifCubit, BoycottDedektifState>(
            builder: (context, dedektifState) {
              final boykotcoLoaded = boykotcoState is BoycottLoaded;
              final dedektifLoaded = dedektifState is BoycottDedektifLoaded;

              final filteredBoykotco = boykotcoLoaded
                  ? _filterBoykotco(boykotcoState.brands)
                  : <BoycottBrand>[];
              final filteredDedektif = dedektifLoaded
                  ? _filterDedektif(dedektifState.brands)
                  : <BoycottDedektifBrand>[];

              final total = switch (_source) {
                BoycottSourceTab.all =>
                  filteredBoykotco.length + filteredDedektif.length,
                BoycottSourceTab.boykotco => filteredBoykotco.length,
                BoycottSourceTab.dedektif => filteredDedektif.length,
              };

              final boykotcoCategories = boykotcoLoaded
                  ? [
                      'Tümü',
                      ...{...boykotcoState.brands.map((b) => b.category)}
                    ]
                  : <String>['Tümü'];

              final dedektifCategories = dedektifLoaded
                  ? _dedektifCategories(dedektifState.brands)
                  : <String>['Tümü'];

              return SafeArea(
                child: Column(
                  children: [
                    BoycottListHeader(
                      title: _sourceTitle,
                      total: total,
                      searchCtrl: _searchCtrl,
                      onSearch: (v) => setState(() => _searchQuery = v),
                      onBack: () => Navigator.pop(context),
                    ),
                    SourceFilterBar(
                      selected: _source,
                      onSelect: (s) => setState(() {
                        _source = s;
                        _searchQuery = '';
                        _searchCtrl.clear();
                      }),
                    ),
                    if (_source == BoycottSourceTab.boykotco)
                      CategoryFilterBar(
                        categories: boykotcoCategories,
                        selected: _boykotcoCategory,
                        onSelect: (c) =>
                            setState(() => _boykotcoCategory = c),
                      ),
                    if (_source == BoycottSourceTab.dedektif) ...[
                      DedektifStatusFilterBar(
                        selected: _dedektifStatus,
                        onSelect: (s) =>
                            setState(() => _dedektifStatus = s),
                      ),
                      BoycottChipBar(
                        categories: dedektifCategories,
                        selected: _dedektifCategory,
                        onSelect: (c) =>
                            setState(() => _dedektifCategory = c),
                      ),
                    ],
                    Expanded(
                      child: _buildBody(
                        boykotcoLoaded: boykotcoLoaded,
                        dedektifLoaded: dedektifLoaded,
                        boykotcoBrands: filteredBoykotco,
                        dedektifBrands: filteredDedektif,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBody({
    required bool boykotcoLoaded,
    required bool dedektifLoaded,
    required List<BoycottBrand> boykotcoBrands,
    required List<BoycottDedektifBrand> dedektifBrands,
  }) {
    switch (_source) {
      case BoycottSourceTab.all:
        return BoycottAllTab(
          boykotcoLoaded: boykotcoLoaded,
          dedektifLoaded: dedektifLoaded,
          boykotcoBrands: boykotcoBrands,
          dedektifBrands: dedektifBrands,
          onBoykotcoTap: (b) => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BoycottBrandDetailPage(brand: b)),
          ),
          onDedektifTap: (b) => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BoycottDedektifDetailPage(brand: b)),
          ),
        );

      case BoycottSourceTab.boykotco:
        if (!boykotcoLoaded) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (boykotcoBrands.isEmpty) return const BoycottEmptyScreen();
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: boykotcoBrands.length,
          itemBuilder: (_, i) => BoycottBrandCard(
            brand: boykotcoBrands[i],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      BoycottBrandDetailPage(brand: boykotcoBrands[i])),
            ),
          ),
        );

      case BoycottSourceTab.dedektif:
        if (!dedektifLoaded) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (dedektifBrands.isEmpty) return const BoycottEmptyScreen();
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: dedektifBrands.length,
          itemBuilder: (_, i) => DedektifBrandCard(
            brand: dedektifBrands[i],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      BoycottDedektifDetailPage(brand: dedektifBrands[i])),
            ),
          ),
        );
    }
  }
}
