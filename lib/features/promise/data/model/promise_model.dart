class Promise {
  final String id;
  final String brandName;
  final DateTime createdAt;
  final bool isKept;

  const Promise({
    required this.id,
    required this.brandName,
    required this.createdAt,
    this.isKept = false,
  });

  Promise copyWith({bool? isKept}) => Promise(
        id: id,
        brandName: brandName,
        createdAt: createdAt,
        isKept: isKept ?? this.isKept,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'brandName': brandName,
        'createdAt': createdAt.toIso8601String(),
        'isKept': isKept,
      };

  factory Promise.fromJson(Map<String, dynamic> json) => Promise(
        id: json['id'] as String,
        brandName: json['brandName'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isKept: json['isKept'] as bool? ?? false,
      );
}
