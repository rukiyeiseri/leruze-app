import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leruze/app.dart';
import 'package:leruze/features/admin/data/user_activity_service.dart';
import 'package:leruze/features/auth/auth_service.dart';
import 'package:leruze/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:leruze/features/profile/data/profile_service.dart';
import 'package:leruze/features/profile/user_profile_form_page.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../boykot/logic/boycott_cubit.dart';
import '../../../boykot/logic/boycott_state.dart';
import '../../../harcama/logic/expense_cubit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  bool _expenseLoaded = false;
  bool _boycottLoaded = false;
  bool _minDelayDone  = false;
  bool _navigating    = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
    context.read<BoycottCubit>().loadBrands();
    context.read<ExpenseCubit>().loadExpenses().then((_) {
      if (mounted) setState(() => _expenseLoaded = true);
      _tryNavigate();
    });
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _minDelayDone = true);
      _tryNavigate();
    });
  }

  Future<void> _tryNavigate() async {
    if (!_expenseLoaded || !_boycottLoaded || !_minDelayDone || _navigating) return;
    _navigating = true;

    Widget destination;
    if (!AuthService.isGuest) {
      await UserActivityService.recordActive();
      final hasProfile = await ProfileService.profileExists();
      destination = hasProfile ? const MainApp() : const UserProfileFormPage();
    } else {
      destination = const OnboardingPage();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => destination,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BoycottCubit, BoycottState>(
      listener: (context, state) {
        if (state is BoycottLoaded || state is BoycottError) {
          _boycottLoaded = true;
          _tryNavigate();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: FadeTransition(
          opacity: _fade,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Image.asset('assets/images/512.png'),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Leruze',
                  style: TextStyle(
                    color: AppColors.surface,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Bilinçli tüketim için rehberiniz',
                  style: TextStyle(
                      color: AppColors.onPrimaryMuted, fontSize: 14),
                ),
                const SizedBox(height: 52),
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: AppColors.onPrimaryMuted,
                    strokeWidth: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
