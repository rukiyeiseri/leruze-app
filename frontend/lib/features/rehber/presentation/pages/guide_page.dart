import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/future_vision_banner.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../widgets/goal_form.dart';
import '../widgets/quick_actions.dart';

class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  final _goalCtrl = TextEditingController();
  String _selectedGoal = '';

  static const _goals = [
    (Icons.home_outlined, 'Yeni Ev'),
    (Icons.directions_car_outlined, 'Yeni Araç'),
    (Icons.flight_outlined, 'Seyahat'),
    (Icons.school_outlined, 'Eğitim'),
    (Icons.favorite_border_rounded, 'Sağlık'),
    (Icons.emergency_outlined, 'Acil Durum'),
  ];

  @override
  void dispose() {
    _goalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(child: MainAppBar()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Hedef Belirleme',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Geleceğiniz için bilinçli adımlar atın. Yeni bir tasarruf hedefi oluşturun.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    GoalForm(
                      ctrl: _goalCtrl,
                      selected: _selectedGoal,
                      goals: _goals,
                      onSelect: (g) => setState(() => _selectedGoal = g),
                      onSubmit: () {
                        if (_goalCtrl.text.isNotEmpty &&
                            _selectedGoal.isNotEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '\'${_goalCtrl.text}\' hedefi oluşturuldu!'),
                              backgroundColor: AppColors.ecoGreen,
                            ),
                          );
                          _goalCtrl.clear();
                          setState(() => _selectedGoal = '');
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const FutureVisionBanner(),
                    const SizedBox(height: 24),
                    Text('Hızlı İşlemler',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    const QuickActions(),
                    const SizedBox(height: 24),
                    Text('Boykot Bilgisi',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    ..._guideCards(context),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  List<Widget> _guideCards(BuildContext context) {
    final cards = [
      (
        Icons.info_outline_rounded,
        'Boykot Nedir?',
        'Bir ürün veya markayı etik gerekçelerle satın almayı reddederek protesto etme eylemi.',
      ),
      (
        Icons.shopping_bag_outlined,
        'Nasıl Boykot Yapılır?',
        'Listedeki markaların ürünlerini almaktan kaçının. Yerli ve etik alternatiflere yönelin.',
      ),
      (
        Icons.public_rounded,
        'Küresel Etki',
        'Milyonlarca bilinçli tüketicinin ortak hareketi şirket politikalarını değiştirebilir.',
      ),
    ];
    return cards
        .map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.sectionRehber,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(c.$1, size: 16, color: AppColors.ecoGreen),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.$2,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(c.$3,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ))
        .toList();
  }
}
