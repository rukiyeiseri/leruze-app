import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../boykot_dedektif/data/model/boycott_dedektif_brand_model.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_cubit.dart';
import '../../../boykot_dedektif/logic/boycott_dedektif_state.dart';
import '../../../boykot_dedektif/presentation/pages/boycott_dedektif_detail_page.dart';
import '../../../boykot_dedektif/presentation/widgets/dedektif_brand_card.dart';
import '../../../boykot_dedektif/presentation/widgets/dedektif_status_filter.dart';
import '../../data/model/boycott_brand_model.dart';
import '../../logic/boycott_cubit.dart';
import '../../logic/boycott_state.dart';
import '../widgets/boycott_brand_card.dart';
import '../widgets/boycott_empty_screen.dart';
import '../widgets/boycott_list_header.dart';
import '../widgets/category_filter_bar.dart';
import 'boycott_brand_detail_page.dart';

enum _SourceTab { all, boykotco, dedektif }

class BoycottListPage extends StatelessWidget {
  const BoycottListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BoycottDedektifCubit()..loadBrands(),
      child: const _BoycottListView(),
    );
  }
}

class _BoycottListView extends StatefulWidget {
  const _BoycottListView();

  @override
  State<_BoycottListView> createState() => _BoycottListViewState();
}

class _BoycottListViewState extends State<_BoycottListView> {
  _SourceTab _source = _SourceTab.all;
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
      result =
          result.where((b) => b.category == _dedektifCategory).toList();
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
        _SourceTab.all => 'Tüm Boykot Listesi',
        _SourceTab.boykotco => 'Boykot.co',
        _SourceTab.dedektif => 'Boykot Dedektif',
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
                _SourceTab.all =>
                  filteredBoykotco.length + filteredDedektif.length,
                _SourceTab.boykotco => filteredBoykotco.length,
                _SourceTab.dedektif => filteredDedektif.length,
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
                    _SourceFilterBar(
                      selected: _source,
                      onSelect: (s) => setState(() {
                        _source = s;
                        _searchQuery = '';
                        _searchCtrl.clear();
                      }),
                    ),
                    if (_source == _SourceTab.boykotco)
                      CategoryFilterBar(
                        categories: boykotcoCategories,
                        selected: _boykotcoCategory,
                        onSelect: (c) =>
                            setState(() => _boykotcoCategory = c),
                      ),
                    if (_source == _SourceTab.dedektif) ...[
                      DedektifStatusFilterBar(
                        selected: _dedektifStatus,
                        onSelect: (s) =>
                            setState(() => _dedektifStatus = s),
                      ),
                      _ChipBar(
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
      case _SourceTab.all:
        return _AllTab(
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

      case _SourceTab.boykotco:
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

      case _SourceTab.dedektif:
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

// ── Kaynak sekme çubuğu ───────────────────────────────────────────────────────

class _SourceFilterBar extends StatelessWidget {
  final _SourceTab selected;
  final ValueChanged<_SourceTab> onSelect;

  const _SourceFilterBar(
      {required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: [
          _SourceChip(
            label: 'Tümü',
            isSelected: selected == _SourceTab.all,
            onTap: () => onSelect(_SourceTab.all),
            accentColor: AppColors.accent,
          ),
          const SizedBox(width: 8),
          _SourceChip(
            label: 'Boykot.co',
            isSelected: selected == _SourceTab.boykotco,
            onTap: () => onSelect(_SourceTab.boykotco),
            accentColor: AppColors.boycottRed,
          ),
          const SizedBox(width: 8),
          _SourceChip(
            label: 'Boykot Dedektif',
            isSelected: selected == _SourceTab.dedektif,
            onTap: () => onSelect(_SourceTab.dedektif),
            accentColor: AppColors.warningYellow,
          ),
        ],
      ),
    );
  }
}

class _SourceChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? accentColor;

  const _SourceChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.accent;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.secondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

// ── Kategori çubuğu (Dedektif sekmesi için) ───────────────────────────────────

class _ChipBar extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelect;

  const _ChipBar(
      {required this.categories,
      required this.selected,
      required this.onSelect});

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

// ── Tümü sekmesi ─────────────────────────────────────────────────────────────

class _AllTab extends StatelessWidget {
  final bool boykotcoLoaded;
  final bool dedektifLoaded;
  final List<BoycottBrand> boykotcoBrands;
  final List<BoycottDedektifBrand> dedektifBrands;
  final ValueChanged<BoycottBrand> onBoykotcoTap;
  final ValueChanged<BoycottDedektifBrand> onDedektifTap;

  const _AllTab({
    required this.boykotcoLoaded,
    required this.dedektifLoaded,
    required this.boykotcoBrands,
    required this.dedektifBrands,
    required this.onBoykotcoTap,
    required this.onDedektifTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Boykot.co bölümü
        SliverToBoxAdapter(
          child: _SectionHeader(
            title: 'Boykot.co',
            count: boykotcoLoaded ? boykotcoBrands.length : null,
            color: AppColors.boycottRed,
            lightColor: AppColors.boycottRedLight,
          ),
        ),
        if (!boykotcoLoaded)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                  child:
                      CircularProgressIndicator(color: AppColors.primary)),
            ),
          )
        else if (boykotcoBrands.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              child: Text('Boykot.co\'da sonuç bulunamadı.',
                  style: TextStyle(color: AppColors.secondary)),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => BoycottBrandCard(
                brand: boykotcoBrands[i],
                onTap: () => onBoykotcoTap(boykotcoBrands[i]),
              ),
              childCount: boykotcoBrands.length,
            ),
          ),

        // Boykot Dedektif bölümü
        SliverToBoxAdapter(
          child: _SectionHeader(
            title: 'Boykot Dedektif',
            count: dedektifLoaded ? dedektifBrands.length : null,
            color: AppColors.warningYellow,
            lightColor: AppColors.warningYellowLight,
          ),
        ),
        if (!dedektifLoaded)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                  child:
                      CircularProgressIndicator(color: AppColors.primary)),
            ),
          )
        else if (dedektifBrands.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              child: Text('Boykot Dedektif\'te sonuç bulunamadı.',
                  style: TextStyle(color: AppColors.secondary)),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => DedektifBrandCard(
                brand: dedektifBrands[i],
                onTap: () => onDedektifTap(dedektifBrands[i]),
              ),
              childCount: dedektifBrands.length,
            ),
          ),

        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

// ── Bölüm başlığı ─────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final int? count;
  final Color color;
  final Color lightColor;

  const _SectionHeader({
    required this.title,
    this.count,
    required this.color,
    required this.lightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          if (count != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: lightColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count marka',
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
