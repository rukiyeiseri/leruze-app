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
    final name = (json['firma_adi'] as String? ?? '').trim();
    final parent = json['ana_firma'] as String?;

    final statusStr = json['status'] as String? ?? 'BOYKOT';
    DedektifBrandStatus status;
    if (statusStr == 'Şüpheli') {
      status = DedektifBrandStatus.suspicious;
    } else if (statusStr == 'Temiz') {
      status = DedektifBrandStatus.clean;
    } else {
      status = DedektifBrandStatus.boycotted;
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

  BoycottDedektifBrand copyWith({
    String? imageUrl,
    DedektifBrandStatus? status,
    String? reason,
  }) =>
      BoycottDedektifBrand(
        category: category,
        brandName: brandName,
        parentCompany: parentCompany,
        status: status ?? this.status,
        brandUrl: brandUrl,
        imageUrl: imageUrl ?? this.imageUrl,
        reason: reason ?? this.reason,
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
    if (url.isEmpty) return '';
    if (url.contains('/../../../')) return '';
    if (url.contains('/public/../')) {
      url = url.replaceFirst('/public/../', '/');
    }
    if (url.contains('external-content.duckduckgo.com')) return '';
    if (url.contains('boykotdedektifi-862x180')) return '';
    // #hash kısmını at (SVG fragment identifier gibi)
    final hashIdx = url.indexOf('#');
    if (hashIdx != -1) url = url.substring(0, hashIdx);
    // SVG desteklenmiyor, initials göster
    if (url.toLowerCase().endsWith('.svg')) return '';
    // Çift slash düzelt: https://domain//path → https://domain/path
    url = url.replaceAllMapped(
      RegExp(r'(https?://[^/]+)(//+)'),
      (m) => '${m.group(1)}/',
    );
    // boykotdedektifi.com görselleri hotlink korumalı; proxy üzerinden yükle
    if (url.contains('boykotdedektifi.com')) {
      final noScheme = url.replaceFirst(RegExp(r'^https?://'), '');
      return 'https://images.weserv.nl/?url=${Uri.encodeComponent(noScheme)}';
    }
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
