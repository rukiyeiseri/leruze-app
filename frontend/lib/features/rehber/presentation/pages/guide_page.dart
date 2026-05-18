import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/services/gemini_goal_service.dart';
import '../../data/model/goal_ai_result.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/future_vision_banner.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../widgets/goal_ai_card.dart';
import '../widgets/goal_form.dart';
import '../widgets/quick_actions.dart';

enum _AiState { idle, loading, success, error }

class GuidePage extends StatefulWidget {
  const GuidePage({super.key});

  @override
  State<GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<GuidePage> {
  final _goalCtrl           = TextEditingController();
  final _incomeCtrl         = TextEditingController();
  final _targetExpensesCtrl = TextEditingController();
  final _scrollCtrl         = ScrollController();

  String   _selectedGoal = '';
  _AiState _aiState      = _AiState.idle;
  GoalAiResult? _aiResult;
  String _submittedGoalName    = '';
  String _submittedCategory    = '';
  bool   _profileLoaded        = false;

  static const _goals = [
    (Icons.home_outlined,            'Yeni Ev'),
    (Icons.directions_car_outlined,  'Yeni Araç'),
    (Icons.flight_outlined,          'Seyahat'),
    (Icons.school_outlined,          'Eğitim'),
    (Icons.favorite_border_rounded,  'Sağlık'),
    (Icons.emergency_outlined,       'Acil Durum'),
  ];

  final _service = GeminiGoalService();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  /// Kayıt sayfasının SharedPreferences'a yazdığı verileri yükler.
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final income  = prefs.getDouble(ProfileKeys.monthlyIncome);
    final target  = prefs.getDouble(ProfileKeys.targetExpenses);

    if (income != null || target != null) {
      setState(() {
        if (income != null) _incomeCtrl.text = income.toStringAsFixed(0);
        if (target != null) _targetExpensesCtrl.text = target.toStringAsFixed(0);
        _profileLoaded = income != null && target != null;
      });
    }
  }

  @override
  void dispose() {
    _goalCtrl.dispose();
    _incomeCtrl.dispose();
    _targetExpensesCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  bool get _formValid =>
      _goalCtrl.text.isNotEmpty &&
      _selectedGoal.isNotEmpty &&
      _incomeCtrl.text.isNotEmpty &&
      _targetExpensesCtrl.text.isNotEmpty;

  Future<void> _handleSubmit(double actualMonthlyExpenses) async {
    if (!_formValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen tüm alanları doldurun.'),
          backgroundColor: AppColors.boycottRed,
        ),
      );
      return;
    }

    final income  = double.tryParse(_incomeCtrl.text) ?? 0;
    final target  = double.tryParse(_targetExpensesCtrl.text) ?? 0;

    if (income <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Geçerli bir aylık gelir girin.'),
          backgroundColor: AppColors.boycottRed,
        ),
      );
      return;
    }

    setState(() {
      _aiState           = _AiState.loading;
      _submittedGoalName = _goalCtrl.text;
      _submittedCategory = _selectedGoal;
      _aiResult          = null;
    });

    await Future.delayed(const Duration(milliseconds: 100));
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }

    try {
      final result = await _service.analyzeGoal(
        goalName:               _submittedGoalName,
        goalCategory:           _submittedCategory,
        monthlyIncome:          income,
        targetMonthlyExpenses:  target,
        actualMonthlyExpenses:  actualMonthlyExpenses,
      );
      if (!mounted) return;
      setState(() {
        _aiResult = result;
        _aiState  = _AiState.success;
      });
      await Future.delayed(const Duration(milliseconds: 100));
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiState = _AiState.error);
      debugPrint('Gemini hata: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Bu ayki gerçek harcamayı ExpenseCubit'ten al
    final expenseState = context.watch<ExpenseCubit>().state;
    final double actualExpenses = expenseState is ExpenseLoaded
        ? expenseState.currentMonthTotal
        : 0;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollCtrl,
          slivers: [
            const SliverToBoxAdapter(child: MainAppBar()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text('Hedef Belirleme',
                        style: Theme.of(context).textTheme.headlineLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Hedefinizi girin, AI ürün fiyatını araştırıp ne zaman ulaşacağınızı hesaplar.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    GoalForm(
                      ctrl:                 _goalCtrl,
                      incomeCtrl:           _incomeCtrl,
                      targetExpensesCtrl:   _targetExpensesCtrl,
                      selected:             _selectedGoal,
                      goals:                _goals,
                      onSelect:             (g) => setState(() => _selectedGoal = g),
                      onSubmit:             () => _handleSubmit(actualExpenses),
                      actualMonthlyExpenses: actualExpenses,
                      profileLoaded:        _profileLoaded,
                    ),
                    const SizedBox(height: 16),
                    _buildAiSection(),
                    if (_aiState != _AiState.idle) const SizedBox(height: 16),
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

  Widget _buildAiSection() {
    switch (_aiState) {
      case _AiState.idle:
        return const SizedBox.shrink();
      case _AiState.loading:
        return const _AiLoadingCard();
      case _AiState.success:
        return GoalAiCard(
          result:       _aiResult!,
          goalName:     _submittedGoalName,
          goalCategory: _submittedCategory,
        );
      case _AiState.error:
        return _AiErrorCard(onRetry: () async {
          final expState = context.read<ExpenseCubit>().state;
          final actual = expState is ExpenseLoaded
              ? expState.currentMonthTotal
              : 0.0;
          await _handleSubmit(actual);
        });
    }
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
                      child:
                          Icon(c.$1, size: 16, color: AppColors.ecoGreen),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.$2,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium),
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

class _AiLoadingCard extends StatelessWidget {
  const _AiLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1740), Color(0xFF2D2A6E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white60),
              ),
              SizedBox(width: 12),
              Text(
                'Gemini AI analiz yapıyor...',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Ürün fiyatı araştırılıyor, harcama durumunuz değerlendiriliyor.',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _AiErrorCard extends StatelessWidget {
  final VoidCallback onRetry;
  const _AiErrorCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.boycottRedLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.boycottRed, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'AI yanıt veremedi. Bağlantınızı kontrol edin.',
              style: TextStyle(color: AppColors.boycottRed, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Tekrar Dene',
                style: TextStyle(color: AppColors.boycottRed)),
          ),
        ],
      ),
    );
  }
}
