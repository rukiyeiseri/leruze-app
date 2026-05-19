import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/widgets/guest_guard.dart';
import '../../../auth/auth_service.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../../harcama/logic/expense_state.dart';
import '../../../add_expense/presentation/pages/add_expense_page.dart';
import '../widgets/activity_content.dart';

class ActivityPage extends StatelessWidget {
  final bool filterBoycotted;
  const ActivityPage({super.key, this.filterBoycotted = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (AuthService.isGuest) {
            GuestGuard.showLoginPrompt(
              context,
              featureHint:
                  'Harcamalarınızı kaydetmek ve takip etmek için giriş yapın.',
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpensePage()),
          );
        },
        backgroundColor: AppColors.sectionAktivite,
        foregroundColor: AppColors.primary,
        elevation: 0,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Harcama Ekle',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: BlocBuilder<ExpenseCubit, ExpenseState>(
          builder: (context, state) {
            if (state is! ExpenseLoaded) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.sectionAktivite));
            }
            return ActivityContent(
                state: state, filterBoycotted: filterBoycotted);
          },
        ),
      ),
    );
  }
}
