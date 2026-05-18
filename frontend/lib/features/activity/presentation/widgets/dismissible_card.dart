import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../harcama/data/model/expense_model.dart';
import '../../../harcama/logic/expense_cubit.dart';
import '../../data/model/expense_ai_result.dart';
import '../../data/services/gemini_expense_service.dart';
import 'expense_ai_card.dart';
import 'expense_card.dart';

enum _AiState { idle, loading, success, error }

class DismissibleCard extends StatefulWidget {
  final Expense expense;
  const DismissibleCard({super.key, required this.expense});

  @override
  State<DismissibleCard> createState() => _DismissibleCardState();
}

class _DismissibleCardState extends State<DismissibleCard> {
  _AiState _aiState = _AiState.idle;
  ExpenseAiResult? _aiResult;

  Future<void> _analyze() async {
    if (_aiState == _AiState.loading) return;
    setState(() => _aiState = _AiState.loading);
    try {
      final result =
          await GeminiExpenseService().analyzeExpense(widget.expense);
      if (!mounted) return;
      setState(() {
        _aiResult = result;
        _aiState = _AiState.success;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiState = _AiState.error);
      debugPrint('GeminiExpenseService error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Dismissible(
          key: ValueKey(widget.expense.id),
          direction: DismissDirection.endToStart,
          background: Container(
            decoration: BoxDecoration(
              color: AppColors.boycottRed,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.delete_outline_rounded, color: Colors.white, size: 24),
                SizedBox(height: 4),
                Text(
                  'Sil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          confirmDismiss: (_) async => _confirmDialog(context),
          onDismissed: (_) {
            context.read<ExpenseCubit>().deleteExpense(widget.expense.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${widget.expense.brandName} silindi'),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                action: SnackBarAction(
                  label: 'Tamam',
                  textColor: AppColors.surface,
                  onPressed: () {},
                ),
              ),
            );
          },
          child: ExpenseCard(
            expense: widget.expense,
            isAnalyzing: _aiState == _AiState.loading,
            isAnalyzed: _aiState == _AiState.success,
            hasAnalysisError: _aiState == _AiState.error,
            onAnalyze: _analyze,
          ),
        ),
        // AI card is OUTSIDE the Dismissible so swipe animation stays compact
        if (_aiState == _AiState.success && _aiResult != null) ...[
          const SizedBox(height: 8),
          ExpenseAiCard(result: _aiResult!),
        ],
        const SizedBox(height: 12),
      ],
    );
  }

  Future<bool?> _confirmDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Harcamayı Sil',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          '${widget.expense.brandName} harcaması kalıcı olarak silinecek.',
          style: const TextStyle(color: AppColors.secondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal',
                style: TextStyle(color: AppColors.secondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.boycottRed,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}
