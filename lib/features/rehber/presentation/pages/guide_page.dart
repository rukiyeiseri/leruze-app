import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/ai_daily_quota_service.dart';
import '../../../../core/services/ai_rate_limiter.dart';
import '../../../../core/services/rewarded_ad_service.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/guest_guard.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../auth/auth_service.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../../../profile/data/profile_service.dart';
import '../../data/model/goal_ai_result.dart';
import '../../data/model/goal_model.dart';
import '../../data/services/gemini_goal_service.dart';
import '../../data/services/goal_firebase_service.dart';
import '../widgets/ai_error_card.dart';
import '../widgets/ai_loading_card.dart';
import '../widgets/empty_goals.dart';
import '../widgets/goal_ai_card.dart';
import '../widgets/goal_form.dart';
import '../widgets/guide_info_cards.dart';
import '../widgets/past_goal_card.dart';
import '../widgets/past_goals_header.dart';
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
  int    _yas            = 0;
  String _medeniDurum    = '';
  double _krediLimiti    = 0;
  double _haricGelir     = 0;
  bool   _profileLoaded  = false;

  List<Goal> _pastGoals    = [];
  bool       _goalsLoading = false;

  static const _aiFeatureKey = 'goal_analysis';
  int _aiCooldownSeconds = 0;
  Timer? _cooldownTimer;
  int _dailyRemaining = AiDailyQuotaService.dailyLimit;
  final _rewardedAdService = RewardedAdService();

  static const _adWatchFeatureKey = 'rewarded_ad_watch';
  static const _adWatchDailyLimit = 3;
  static const _adWatchCooldown = Duration(hours: 8); // 24h / 3 hak
  int _adWatchesRemaining = _adWatchDailyLimit;
  int _adWatchCooldownSeconds = 0;
  Timer? _adCooldownTimer;

  int get _dailyCap =>
      AiDailyQuotaService.dailyLimit +
      (_adWatchDailyLimit - _adWatchesRemaining) * 5;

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
    _refreshCooldown();
    _refreshDailyQuota();
    _refreshAdWatchState();
    _rewardedAdService.preload();
  }

  Future<void> _refreshDailyQuota() async {
    final remaining = await AiDailyQuotaService.remaining(_aiFeatureKey);
    if (mounted) setState(() => _dailyRemaining = remaining);
  }

  Future<void> _refreshAdWatchState() async {
    final remaining = await AiDailyQuotaService.remaining(_adWatchFeatureKey,
        limit: _adWatchDailyLimit);
    final cooldownLeft = await AiRateLimiter.secondsRemaining(
        _adWatchFeatureKey,
        cooldown: _adWatchCooldown);
    if (!mounted) return;
    setState(() {
      _adWatchesRemaining = remaining;
      _adWatchCooldownSeconds = cooldownLeft;
    });
    _adCooldownTimer?.cancel();
    if (cooldownLeft <= 0) return;
    _adCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _adWatchCooldownSeconds--);
      if (_adWatchCooldownSeconds <= 0) timer.cancel();
    });
  }

  Future<void> _watchRewardedAd() async {
    if (_adWatchCooldownSeconds > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Reklam izleme hakkınız ${_formatHms(_adWatchCooldownSeconds)} sonra yenilenecek.'),
          backgroundColor: AppColors.boycottRed,
        ),
      );
      return;
    }
    if (_adWatchesRemaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Bugünkü reklam izleme hakkınız ($_adWatchDailyLimit) doldu.'),
          backgroundColor: AppColors.boycottRed,
        ),
      );
      return;
    }

    final earned = await _rewardedAdService.show();
    if (!mounted) return;
    if (earned) {
      final remaining =
          await AiDailyQuotaService.grantBonus(_aiFeatureKey);
      await AiRateLimiter.recordCall(_adWatchFeatureKey);
      final adWatchesLeft = await AiDailyQuotaService.consumeOne(
          _adWatchFeatureKey,
          limit: _adWatchDailyLimit);
      if (!mounted) return;
      setState(() => _dailyRemaining = remaining);
      unawaited(_refreshAdWatchState());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Tebrikler! 5 ekstra AI hakkı kazandınız. Kalan reklam hakkınız: $adWatchesLeft/$_adWatchDailyLimit'),
          backgroundColor: AppColors.ecoGreen,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Reklam gösterilemedi. Lütfen daha sonra tekrar deneyin.'),
          backgroundColor: AppColors.boycottRed,
        ),
      );
    }
  }

  String _formatHms(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (hours > 0) return '$hours sa $minutes dk';
    final seconds = totalSeconds % 60;
    if (minutes > 0) return '$minutes dk $seconds sn';
    return '$seconds sn';
  }

  Future<void> _refreshCooldown() async {
    final remaining = await AiRateLimiter.secondsRemaining(_aiFeatureKey);
    if (!mounted) return;
    setState(() => _aiCooldownSeconds = remaining);
    _cooldownTimer?.cancel();
    if (remaining <= 0) return;
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _aiCooldownSeconds--);
      if (_aiCooldownSeconds <= 0) timer.cancel();
    });
  }

  Future<void> _loadProfile() async {
    final data = await ProfileService.getProfile();
    if (data == null) return;
    final income = (data['aylikGelir']     as num?)?.toDouble() ?? 0;
    final target = (data['ortalamaHarcama'] as num?)?.toDouble() ?? 0;
    if (mounted) {
      setState(() {
        _income        = income;
        _targetExpenses = target;
        _yas           = (data['yas']          as num?)?.toInt()    ?? 0;
        _medeniDurum   = (data['medeniDurum']  as String?) ?? '';
        _krediLimiti   = (data['krediLimiti']  as num?)?.toDouble() ?? 0;
        _haricGelir    = (data['haricGelir']   as num?)?.toDouble() ?? 0;
        _profileLoaded = income > 0;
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
    _cooldownTimer?.cancel();
    _adCooldownTimer?.cancel();
    _rewardedAdService.dispose();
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

    final remaining = await AiRateLimiter.secondsRemaining(_aiFeatureKey);
    if (remaining > 0) {
      if (!mounted) return;
      setState(() => _aiCooldownSeconds = remaining);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'AI kontrolü çok sık yapılamaz. Lütfen $remaining saniye bekleyin.'),
          backgroundColor: AppColors.boycottRed,
        ),
      );
      return;
    }

    final dailyRemaining = await AiDailyQuotaService.remaining(_aiFeatureKey);
    if (dailyRemaining <= 0) {
      if (!mounted) return;
      setState(() => _dailyRemaining = dailyRemaining);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Bugünlük AI hakkınız bitti. Reklam izleyerek 5 ekstra hak kazanabilirsiniz.'),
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
        yas:                   _yas,
        medeniDurum:           _medeniDurum,
        krediLimiti:           _krediLimiti,
        haricGelir:            _haricGelir,
      );
      if (!mounted) return;

      await AiRateLimiter.recordCall(_aiFeatureKey);
      unawaited(_refreshCooldown());
      final quotaLeft = await AiDailyQuotaService.consumeOne(_aiFeatureKey);
      if (mounted) setState(() => _dailyRemaining = quotaLeft);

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
    final bool isGuest = AuthService.isGuest;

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

                    // ── Hedef formu: misafir → blur + kilit, üye → gerçek form ──
                    if (isGuest)
                      _LockedGoalSection(
                        onLoginTap: () => GuestGuard.showLoginPrompt(
                          context,
                          featureHint:
                              'Hedef belirlemek ve kaydetmek için bir hesap oluşturun veya giriş yapın.',
                        ),
                      )
                    else ...[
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
                        aiCooldownSeconds:     _aiCooldownSeconds,
                        dailyRemaining:        _dailyRemaining,
                        dailyCap:              _dailyCap,
                        onWatchAd:             _watchRewardedAd,
                        adWatchesRemaining:    _adWatchesRemaining,
                        adWatchDailyLimit:     _adWatchDailyLimit,
                        adWatchCooldownSeconds: _adWatchCooldownSeconds,
                      ),
                      const SizedBox(height: 16),
                      _buildAiSection(),
                      if (_aiState != _AiState.idle) const SizedBox(height: 16),
                    ],

                    const SizedBox(height: 24),

                    // ── Geçmiş hedefler ──
                    if (isGuest) ...[
                      GuestLockBanner(
                        message:
                            'Geçmiş hedeflerinizi kaydetmek ve görüntülemek için giriş yapın.',
                        featureHint:
                            'Hedef geçmişinizi görmek ve yeni hedeflerinizi kaydetmek için bir hesap oluşturun veya giriş yapın.',
                      ),
                      const SizedBox(height: 24),
                    ] else ...[
                      PastGoalsHeader(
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
                        const EmptyGoals()
                      else
                        ..._pastGoals.map((g) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: PastGoalCard(
                                goal: g,
                                onDelete: () => _deleteGoal(g.id),
                              ),
                            )),
                      const SizedBox(height: 24),
                    ],

                    // ── Hızlı İşlemler & Boykot Bilgisi (herkese açık) ──
                    Text('Hızlı İşlemler',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    const QuickActions(),
                    const SizedBox(height: 24),
                    Text('Boykot Bilgisi',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 12),
                    const GuideInfoCards(),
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
        return const AiLoadingCard();
      case _AiState.success:
        return GoalAiCard(
          result:       _aiResult!,
          goalName:     _submittedGoalName,
          goalCategory: _submittedCategory,
        );
      case _AiState.error:
        return AiErrorCard(onRetry: () async {
          final expState = context.read<ExpenseCubit>().state;
          final actual =
              expState is ExpenseLoaded ? expState.currentMonthTotal : 0.0;
          await _handleSubmit(actual);
        });
    }
  }
}

// ── Blur + kilit overlay ──────────────────────────────────────────────────────

class _LockedGoalSection extends StatelessWidget {
  final VoidCallback onLoginTap;
  const _LockedGoalSection({required this.onLoginTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Blurred fake form
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fake text field
                  Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Fake category chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(6, (i) => Container(
                      width: 76,
                      height: 34,
                      decoration: BoxDecoration(
                        color: i == 0
                            ? AppColors.accentLight
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.divider),
                      ),
                    )),
                  ),
                  const SizedBox(height: 16),
                  // Fake stats row
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Fake button
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Semi-transparent overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),

        // Lock UI
        Positioned.fill(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_rounded,
                    size: 36, color: AppColors.accent),
              ),
              const SizedBox(height: 14),
              const Text(
                'Hedef Belirleme',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary),
              ),
              const SizedBox(height: 6),
              Text(
                'Bu özelliği kullanmak için\ngiriş yapmanız gerekiyor.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    color: AppColors.secondary,
                    height: 1.4),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: onLoginTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 12),
                ),
                child: const Text('Giriş Yap',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
