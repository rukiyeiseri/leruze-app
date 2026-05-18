import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../auth/auth_service.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../../../profile/data/profile_service.dart';
import '../../data/model/goal_ai_result.dart';
import '../../data/model/goal_model.dart';
import '../../data/services/gemini_goal_service.dart';
import '../../data/services/goal_firebase_service.dart';
import 'goal_detail_page.dart';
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
  final _goalCtrl   = TextEditingController();
  final _scrollCtrl = ScrollController();

  String    _selectedGoal = '';
  _AiState  _aiState      = _AiState.idle;
  GoalAiResult? _aiResult;
  String _submittedGoalName = '';
  String _submittedCategory = '';

  double _income         = 0;
  double _targetExpenses = 0;
  bool   _profileLoaded  = false;

  List<Goal> _pastGoals    = [];
  bool       _goalsLoading = false;

  static const _uuid = Uuid();

  static const _goals = [
    ('🏠', 'Yeni Ev'),
    ('🚗', 'Yeni Araç'),
    ('✈️', 'Seyahat'),
    ('📚', 'Eğitim'),
    ('❤️', 'Sağlık'),
    ('💻', 'Teknoloji'),
    ('💍', 'Düğün/Nişan'),
    ('💰', 'Yatırım'),
    ('🚨', 'Acil Durum'),
    ('•', 'Diğer'),
  ];

  final _service = GeminiGoalService();

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadPastGoals();
  }

  Future<void> _loadProfile() async {
    final data = await ProfileService.getProfile();
    if (data == null) return;
    final income = (data['aylikGelir'] as num?)?.toDouble() ?? 0;
    final target = (data['ortalamaHarcama'] as num?)?.toDouble() ?? 0;
    if (mounted) {
      setState(() {
        _income         = income;
        _targetExpenses = target;
        _profileLoaded  = income > 0;
      });
    }
  }

  Future<void> _loadPastGoals() async {
    if (AuthService.isGuest) return;
    setState(() => _goalsLoading = true);
    final goals = await GoalFirebaseService.loadGoals();
    if (mounted) setState(() { _pastGoals = goals; _goalsLoading = false; });
  }

  @override
  void dispose() {
    _goalCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  bool get _formValid =>
      _goalCtrl.text.isNotEmpty && _selectedGoal.isNotEmpty;

  Future<void> _handleSubmit(double actualMonthlyExpenses) async {
    if (!_formValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen hedef adı ve kategori seçin.'),
          backgroundColor: AppColors.boycottRed,
        ),
      );
      return;
    }
    if (_income <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profilinizde aylık gelir bilgisi bulunamadı.'),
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
      _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
    }

    try {
      final result = await _service.analyzeGoal(
        goalName:              _submittedGoalName,
        goalCategory:          _submittedCategory,
        monthlyIncome:         _income,
        targetMonthlyExpenses: _targetExpenses,
        actualMonthlyExpenses: actualMonthlyExpenses,
      );
      if (!mounted) return;

      setState(() { _aiResult = result; _aiState = _AiState.success; });

      if (!AuthService.isGuest) {
        final goal = Goal(
          id:             _uuid.v4(),
          goalName:       _submittedGoalName,
          goalCategory:   _submittedCategory,
          estimatedPrice: result.estimatedPrice,
          durationText:   result.durationText,
          monthlySavings: result.monthlySavings,
          mainAdvice:     result.mainAdvice,
          tips:           result.tips,
          createdAt:      DateTime.now(),
        );
        await GoalFirebaseService.saveGoal(goal);
        if (mounted) setState(() => _pastGoals = [goal, ..._pastGoals]);
      }

      await Future.delayed(const Duration(milliseconds: 100));
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiState = _AiState.error);
      debugPrint('Gemini hata: $e');
    }
  }

  Future<void> _deleteGoal(String id) async {
    await GoalFirebaseService.deleteGoal(id);
    if (mounted) setState(() => _pastGoals.removeWhere((g) => g.id == id));
  }

  @override
  Widget build(BuildContext context) {
    final expenseState = context.watch<ExpenseCubit>().state;
    final double actualExpenses =
        expenseState is ExpenseLoaded ? expenseState.currentMonthTotal : 0;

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
                      ctrl:                  _goalCtrl,
                      selected:              _selectedGoal,
                      goals:                 _goals,
                      onSelect:              (g) => setState(() => _selectedGoal = g),
                      onSubmit:              () => _handleSubmit(actualExpenses),
                      actualMonthlyExpenses: actualExpenses,
                      monthlyIncome:         _income,
                      targetExpenses:        _targetExpenses,
                      profileLoaded:         _profileLoaded,
                    ),
                    const SizedBox(height: 16),
                    _buildAiSection(),
                    if (_aiState != _AiState.idle) const SizedBox(height: 16),
                    const SizedBox(height: 24),

                    // Geçmiş hedefler
                    if (!AuthService.isGuest) ...[
                      _PastGoalsHeader(
                        count: _pastGoals.length,
                        loading: _goalsLoading,
                      ),
                      const SizedBox(height: 12),
                      if (_goalsLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else if (_pastGoals.isEmpty)
                        _EmptyGoals()
                      else
                        ..._pastGoals.map((g) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _PastGoalCard(
                                goal: g,
                                onDelete: () => _deleteGoal(g.id),
                              ),
                            )),
                      const SizedBox(height: 24),
                    ],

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
          final actual =
              expState is ExpenseLoaded ? expState.currentMonthTotal : 0.0;
          await _handleSubmit(actual);
        });
    }
  }

  List<Widget> _guideCards(BuildContext context) {
    final cards = [
      (Icons.info_outline_rounded, 'Boykot Nedir?',
          'Bir ürün veya markayı etik gerekçelerle satın almayı reddederek protesto etme eylemi.'),
      (Icons.shopping_bag_outlined, 'Nasıl Boykot Yapılır?',
          'Listedeki markaların ürünlerini almaktan kaçının. Yerli ve etik alternatiflere yönelin.'),
      (Icons.public_rounded, 'Küresel Etki',
          'Milyonlarca bilinçli tüketicinin ortak hareketi şirket politikalarını değiştirebilir.'),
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
                              style:
                                  Theme.of(context).textTheme.titleMedium),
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


class _PastGoalsHeader extends StatelessWidget {
  final int count;
  final bool loading;
  const _PastGoalsHeader({required this.count, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('Geçmiş Hedefler',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(width: 8),
        if (!loading && count > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('$count',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent)),
          ),
      ],
    );
  }
}

class _EmptyGoals extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(Icons.flag_outlined, size: 32, color: AppColors.hint),
            SizedBox(height: 8),
            Text('Henüz hedef belirlemediniz.',
                style: TextStyle(color: AppColors.hint, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _PastGoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback onDelete;
  const _PastGoalCard({required this.goal, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => GoalDetailPage(goal: goal)),
      ),
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.flag_outlined,
                size: 20, color: AppColors.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(goal.goalName,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
                const SizedBox(height: 2),
                Text(
                  '${goal.goalCategory} · ${goal.durationText}',
                  style: const TextStyle(
                      fontSize: 15, color: AppColors.secondary),
                ),
                const SizedBox(height: 2),
                Text(
                  '${goal.estimatedPrice > 0 ? _shortPrice(goal.estimatedPrice) : '—'} · ${goal.monthlySavings.toStringAsFixed(0)} ₺/ay tasarruf',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.hint),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                size: 20, color: AppColors.hint),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                title: const Text('Hedefi Sil'),
                content:
                    Text('"${goal.goalName}" hedefini silmek istiyor musunuz?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('İptal')),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red),
                    onPressed: () {
                      Navigator.pop(context);
                      onDelete();
                    },
                    child: const Text('Sil',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  String _shortPrice(double price) {
    if (price >= 1000000) return '${(price / 1000000).toStringAsFixed(1)}M ₺';
    if (price >= 1000) return '${(price / 1000).toStringAsFixed(0)}K ₺';
    return '${price.toStringAsFixed(0)} ₺';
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
              Text('Gemini AI analiz yapıyor...',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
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
            child: Text('AI yanıt veremedi. Bağlantınızı kontrol edin.',
                style: TextStyle(color: AppColors.boycottRed, fontSize: 13)),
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
