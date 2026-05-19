class ExpenseAnalysis {
  final double waterLitres;
  final double carbonKg;
  final double landM2;
  final double treesCount;
  final String ecoSummary;
  final String financialSummary;
  final List<String> tips;
  // 0=unknown, 1=iyi, 2=orta, 3=dikkat
  final int statusRating;

  const ExpenseAnalysis({
    required this.waterLitres,
    required this.carbonKg,
    required this.landM2,
    required this.treesCount,
    required this.ecoSummary,
    this.financialSummary = '',
    required this.tips,
    this.statusRating = 0,
  });

  Map<String, dynamic> toJson() => {
        'waterLitres': waterLitres,
        'carbonKg': carbonKg,
        'landM2': landM2,
        'treesCount': treesCount,
        'ecoSummary': ecoSummary,
        'financialSummary': financialSummary,
        'tips': tips,
        'statusRating': statusRating,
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
        statusRating: (json['statusRating'] as num?)?.toInt() ?? 0,
      );
}
