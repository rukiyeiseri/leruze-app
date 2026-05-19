class AlternativeBrand {
  final String name;
  final double waterDiffPct;
  final double carbonDiffPct;
  final double landDiffPct;
  final double treesDiffPct;
  final double priceDiffPct; // negative = cheaper = financially better

  const AlternativeBrand({
    required this.name,
    required this.waterDiffPct,
    required this.carbonDiffPct,
    required this.landDiffPct,
    required this.treesDiffPct,
    this.priceDiffPct = 0,
  });
}

class ExpenseAiResult {
  final double waterLitres;
  final double carbonKg;
  final double landM2;
  final double treesCount;
  final String ecoSummary;
  final String financialSummary;
  final List<AlternativeBrand> alternatives;
  final List<String> tips;
  // 0=unknown, 1=iyi, 2=orta, 3=dikkat
  final int statusRating;

  const ExpenseAiResult({
    required this.waterLitres,
    required this.carbonKg,
    required this.landM2,
    required this.treesCount,
    required this.ecoSummary,
    this.financialSummary = '',
    required this.alternatives,
    required this.tips,
    this.statusRating = 0,
  });
}
