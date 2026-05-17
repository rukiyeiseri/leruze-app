class BoycottBrand {
  final String category;
  final String brandName;
  final String brandUrl;
  final String imageUrl;
  final String shortDescription;
  final String reason;

  const BoycottBrand({
    required this.category,
    required this.brandName,
    required this.brandUrl,
    required this.imageUrl,
    required this.shortDescription,
    required this.reason,
  });

  factory BoycottBrand.fromJson(Map<String, dynamic> json) => BoycottBrand(
        category: json['kategori'] as String? ?? '',
        brandName: json['firma_adi'] as String? ?? '',
        brandUrl: json['firma_url'] as String? ?? '',
        imageUrl: json['gorsel_url'] as String? ?? '',
        shortDescription: json['kisa_aciklama'] as String? ?? '',
        reason: json['neden'] as String? ?? '',
      );

  String get initials {
    final words = brandName.trim().split(' ');
    if (words.isEmpty) return '?';
    if (words.length == 1) return words[0][0].toUpperCase();
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }
}
