class ExpenseAnalysis {
  final double waterLitres;
  final double carbonKg;
  final double landM2;
  final double treesCount;
  final String ecoSummary;
  final String financialSummary;
  final List<String> tips;

  const ExpenseAnalysis({
    required this.waterLitres,
    required this.carbonKg,
    required this.landM2,
    required this.treesCount,
    required this.ecoSummary,
    this.financialSummary = '',
    required this.tips,
  });

  Map<String, dynamic> toJson() => {
        'waterLitres': waterLitres,
        'carbonKg': carbonKg,
        'landM2': landM2,
        'treesCount': treesCount,
        'ecoSummary': ecoSummary,
        'financialSummary': financialSummary,
        'tips': tips,
      };

  factory ExpenseAnalysis.fromJson(Map<String, dynamic> json) => ExpenseAnalysis(
        waterLitres: (json['waterLitres'] as num?)?.toDouble() ?? 0,
        carbonKg: (json['carbonKg'] as num?)?.toDouble() ?? 0,
        landM2: (json['landM2'] as num?)?.toDouble() ?? 0,
        treesCount: (json['treesCount'] as num?)?.toDouble() ?? 0,
        ecoSummary: json['ecoSummary'] as String? ?? '',
        financialSummary: json['financialSummary'] as String? ?? '',
        tips: ((json['tips'] as List<dynamic>?) ?? [])
            .map((e) => e.toString())
            .toList(),
      );
}
