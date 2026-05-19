class GoalAiResult {
  final double estimatedPrice;
  final String priceExplanation;
  final String durationText;
  final double monthlySavings;
  final double actualMonthlyExpenses;
  final double targetMonthlyExpenses;
  final bool isUnderBudget;
  final String mainAdvice;
  final List<String> tips;

  const GoalAiResult({
    required this.estimatedPrice,
    required this.priceExplanation,
    required this.durationText,
    required this.monthlySavings,
    required this.actualMonthlyExpenses,
    required this.targetMonthlyExpenses,
    required this.isUnderBudget,
    required this.mainAdvice,
    required this.tips,
  });
}
