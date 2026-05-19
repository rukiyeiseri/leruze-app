import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_constants.dart';
import '../model/boycott_dedektif_brand_model.dart';

class BoycottDedektifService {
  Future<List<BoycottDedektifBrand>> loadBrands() async {
    final jsonString =
        await rootBundle.loadString(AppConstants.boycottDedektifDataPath);
    final Map<String, dynamic> jsonMap =
        json.decode(jsonString) as Map<String, dynamic>;

    // Geçiş 1: alternatif listelerinden marka_adı → logo_url haritası oluştur.
    // JSON'daki gorsel_url alanı tüm kategoride aynı (scraping hatası),
    // alternatif_gorsel_url alanı ise markaya özgü doğru logoları içeriyor.
    final logoLookup = <String, String>{};
    for (final entry in jsonMap.entries) {
      for (final item in (entry.value as List<dynamic>)) {
        final m = item as Map<String, dynamic>;
        final altNames =
            (m['alternatif_adi'] as String? ?? '').split(' | ');
        final altImgs =
            (m['alternatif_gorsel_url'] as String? ?? '').split(' | ');
        for (int i = 0; i < altNames.length && i < altImgs.length; i++) {
          final key = altNames[i].trim().toLowerCase();
          final url = _cleanUrl(altImgs[i].trim());
          if (key.isNotEmpty && url.isNotEmpty && !logoLookup.containsKey(key)) {
            logoLookup[key] = url;
          }
        }
      }
    }

    // Geçiş 2: markalar oluşturulurken haritadan doğru logo atanır.
    final brands = <BoycottDedektifBrand>[];
    for (final entry in jsonMap.entries) {
      for (final item in (entry.value as List<dynamic>)) {
        var brand =
            BoycottDedektifBrand.fromJson(item as Map<String, dynamic>);
        if (brand.brandName.isEmpty) continue;

        // gorsel_url alanı da temizlenmeli (scraping hatalarından korunmak için)
        final cleanedImageUrl = _cleanUrl(brand.imageUrl);

        final resolved = logoLookup[brand.brandName.toLowerCase()];
        final finalUrl = (resolved != null && resolved.isNotEmpty)
            ? resolved
            : cleanedImageUrl;
        brand = brand.copyWith(imageUrl: finalUrl);
        brands.add(brand);
      }
    }

    return brands;
  }

  List<String> extractCategories(List<BoycottDedektifBrand> brands) {
    final categories = brands.map((b) => b.category).toSet().toList()
      ..sort();
    return ['Tümü', ...categories];
  }

  /// Geçersiz path, SVG, #hash, expire olan proxy URL'leri ve placeholder logoları temizler.
  /// boykotdedektifi.com URL'lerini images.weserv.nl üzerinden proxy'ler (hotlink koruması bypass).
  static String _cleanUrl(String url) {
    if (url.isEmpty) return '';
    // Geçersiz path'ler
    if (url.contains('/../../../')) return '';
    if (url.contains('/public/../')) {
      url = url.replaceFirst('/public/../', '/');
    }
    // Expire olan DuckDuckGo proxy URL'leri
    if (url.contains('external-content.duckduckgo.com')) return '';
    // Site placeholder logosu (gerçek marka görseli değil)
    if (url.contains('boykotdedektifi-862x180')) return '';
    if (url.contains('boykotdedektifi-logo')) return '';
    // #hash kısmını at (SVG fragment identifier)
    final hashIdx = url.indexOf('#');
    if (hashIdx != -1) url = url.substring(0, hashIdx);
    // SVG desteklenmiyor
    if (url.toLowerCase().endsWith('.svg')) return '';
    // Çift slash düzelt: https://domain//path → https://domain/path
    url = url.replaceAllMapped(
      RegExp(r'(https?://[^/]+)(//+)'),
      (m) => '${m.group(1)}/',
    );
    // boykotdedektifi.com görselleri sunucu tarafından engelleniyor;
    // images.weserv.nl CDN proxy'si üzerinden yükle.
    if (url.contains('boykotdedektifi.com')) {
      final noScheme = url.replaceFirst(RegExp(r'^https?://'), '');
      return 'https://images.weserv.nl/?url=${Uri.encodeComponent(noScheme)}';
    }
    return url;
  }
}
