class AppConstants {
  static const String appName = 'Conscious Finance';
  static const String boycottDataPath = 'assets/data/boykot_firmalar.json';
  static const String boycottDedektifDataPath = 'assets/data/boykot_dedektif.json';

  static const List<String> categories = [
    'Gıda & Market',
    'Giyim',
    'Teknoloji',
    'Ulaşım',
    'Enerji',
    'Sağlık',
    'Eğlence',
    'Eğitim',
    'Diğer',
  ];

  static const Map<String, String> categoryIcons = {
    'Gıda & Market': '🛒',
    'Giyim': '👕',
    'Teknoloji': '💻',
    'Ulaşım': '🚗',
    'Enerji': '⚡',
    'Sağlık': '❤️',
    'Eğlence': '🎬',
    'Eğitim': '📚',
    'Diğer': '•',
  };

  // Alternatives shown when a boycott brand is detected, by category
  static const Map<String, List<Map<String, String>>> alternatives = {
    'Giyim': [
      {'name': 'EcoWear Collective', 'description': '%100 Geri Dönüştürülmüş Pamuk • Etik Üretim'},
      {'name': 'Local Artisan', 'description': 'Sıfır Karbon Lojistik • Yerel İş Gücü'},
    ],
    'Teknoloji': [
      {'name': 'Refurbished Tech', 'description': 'Yenilenmiş Ürün • %70 Daha Az Karbon'},
      {'name': 'Yerli Teknoloji', 'description': 'Yerli Üretim • Etik Tedarik Zinciri'},
    ],
    'Gıda & Market': [
      {'name': 'Sürdürülebilir Market', 'description': 'Organik • Yerel Çiftçi Desteği'},
      {'name': 'Local Linen Art', 'description': 'Sıfır Atık • Doğal İçerikler'},
    ],
  };
}
