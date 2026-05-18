import 'expense_analysis.dart';

class Expense {
  final String id;
  final String brandName;
  final double amount;
  final String category;
  final DateTime date;
  final String notes;
  final bool isBoycotted;
  final String boycottReason;
  final String imageUrl;
  final ExpenseAnalysis? analysis;

  const Expense({
    required this.id,
    required this.brandName,
    required this.amount,
    required this.category,
    required this.date,
    this.notes = '',
    this.isBoycotted = false,
    this.boycottReason = '',
    this.imageUrl = '',
    this.analysis,
  });

  Expense withAnalysis(ExpenseAnalysis a) => Expense(
        id: id,
        brandName: brandName,
        amount: amount,
        category: category,
        date: date,
        notes: notes,
        isBoycotted: isBoycotted,
        boycottReason: boycottReason,
        imageUrl: imageUrl,
        analysis: a,
      );

  String get initials {
    final words = brandName.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words[0].isEmpty) return '?';
    if (words.length == 1) return words[0][0].toUpperCase();
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'brandName': brandName,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
        'notes': notes,
        'isBoycotted': isBoycotted,
        'boycottReason': boycottReason,
        'imageUrl': imageUrl,
        if (analysis != null) 'analysis': analysis!.toJson(),
      };

  factory Expense.fromJson(Map<String, dynamic> json) {
    final aJson = json['analysis'] as Map<String, dynamic>?;
    return Expense(
      id: json['id'] as String,
      brandName: (json['brandName'] ?? json['firmaAdi']) as String,
      amount: (json['amount'] ?? json['tutar'] as num).toDouble(),
      category: (json['category'] ?? json['kategori']) as String,
      date: DateTime.parse((json['date'] ?? json['tarih']) as String),
      notes: (json['notes'] ?? json['notlar'] ?? '') as String,
      isBoycotted: (json['isBoycotted'] ?? json['isBoykot'] ?? false) as bool,
      boycottReason:
          (json['boycottReason'] ?? json['boycottNeden'] ?? '') as String,
      imageUrl: (json['imageUrl'] ?? json['gorselUrl'] ?? '') as String,
      analysis: aJson != null ? ExpenseAnalysis.fromJson(aJson) : null,
    );
  }
}
