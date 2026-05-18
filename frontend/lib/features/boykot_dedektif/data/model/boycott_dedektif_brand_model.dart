enum DedektifBrandStatus { boycotted, suspicious, clean }

class BoycottDedektifBrand {
  final String category;
  final String brandName;
  final String? parentCompany;
  final DedektifBrandStatus status;
  final String brandUrl;
  final String imageUrl;
  final String reason;
  final List<String> alternatives;
  final List<String> alternativeImages;

  const BoycottDedektifBrand({
    required this.category,
    required this.brandName,
    this.parentCompany,
    required this.status,
    required this.brandUrl,
    required this.imageUrl,
    required this.reason,
    required this.alternatives,
    required this.alternativeImages,
  });

  factory BoycottDedektifBrand.fromJson(Map<String, dynamic> json) {
    final rawName = json['firma_adi'] as String? ?? '';
    final parts = rawName
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty && s != 'Detaylı Görüntüle')
        .toList();

    final statusStr = parts.isNotEmpty ? parts[0] : '';
    final name = parts.length > 1 ? parts[1] : rawName.trim();
    final parent = parts.length > 2 ? parts[2] : null;

    DedektifBrandStatus status;
    if (statusStr.contains('BOYKOT')) {
      status = DedektifBrandStatus.boycotted;
    } else if (statusStr.contains('Şüpheli')) {
      status = DedektifBrandStatus.suspicious;
    } else {
      status = DedektifBrandStatus.clean;
    }

    final altStr = json['alternatif_adi'] as String? ?? '';
    final alternatives = altStr.isNotEmpty
        ? altStr.split(' | ').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    final altImgStr = json['alternatif_gorsel_url'] as String? ?? '';
    final alternativeImages = altImgStr.isNotEmpty
        ? altImgStr
            .split(' | ')
            .map((s) => _cleanUrl(s.trim()))
            .where((s) => s.isNotEmpty)
            .toList()
        : <String>[];

    return BoycottDedektifBrand(
      category: json['kategori'] as String? ?? '',
      brandName: name,
      parentCompany: parent,
      status: status,
      brandUrl: json['firma_url'] as String? ?? '',
      imageUrl: json['gorsel_url'] as String? ?? '',
      reason: json['neden'] as String? ?? '',
      alternatives: alternatives,
      alternativeImages: alternativeImages,
    );
  }

  BoycottDedektifBrand copyWith({String? imageUrl}) => BoycottDedektifBrand(
        category: category,
        brandName: brandName,
        parentCompany: parentCompany,
        status: status,
        brandUrl: brandUrl,
        imageUrl: imageUrl ?? this.imageUrl,
        reason: reason,
        alternatives: alternatives,
        alternativeImages: alternativeImages,
      );

  String get initials {
    final words = brandName.trim().split(' ');
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      return words[0].isEmpty ? '?' : words[0][0].toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  static String _cleanUrl(String url) {
    if (url.contains('/../../../')) return '';
    if (url.contains('/public/../')) {
      url = url.replaceFirst('/public/../', '/');
    }
    // #hash kısmını at (SVG fragment identifier gibi)
    final hashIdx = url.indexOf('#');
    if (hashIdx != -1) url = url.substring(0, hashIdx);
    // SVG desteklenmiyor, initials göster
    if (url.toLowerCase().endsWith('.svg')) return '';
    return url;
  }

  String get statusLabel {
    switch (status) {
      case DedektifBrandStatus.boycotted:
        return 'BOYKOT';
      case DedektifBrandStatus.suspicious:
        return 'ŞÜPHELİ';
      case DedektifBrandStatus.clean:
        return 'TEMİZ';
    }
  }
}
