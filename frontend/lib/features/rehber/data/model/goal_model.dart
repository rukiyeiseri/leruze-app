class Goal {
  final String id;
  final String goalName;
  final String goalCategory;
  final double estimatedPrice;
  final String durationText;
  final double monthlySavings;
  final String mainAdvice;
  final List<String> tips;
  final DateTime createdAt;

  const Goal({
    required this.id,
    required this.goalName,
    required this.goalCategory,
    required this.estimatedPrice,
    required this.durationText,
    required this.monthlySavings,
    required this.mainAdvice,
    required this.tips,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'goalName': goalName,
        'goalCategory': goalCategory,
        'estimatedPrice': estimatedPrice,
        'durationText': durationText,
        'monthlySavings': monthlySavings,
        'mainAdvice': mainAdvice,
        'tips': tips,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        id: json['id'] as String,
        goalName: json['goalName'] as String,
        goalCategory: json['goalCategory'] as String,
        estimatedPrice: (json['estimatedPrice'] as num).toDouble(),
        durationText: json['durationText'] as String,
        monthlySavings: (json['monthlySavings'] as num).toDouble(),
        mainAdvice: json['mainAdvice'] as String,
        tips: List<String>.from(json['tips'] as List),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
