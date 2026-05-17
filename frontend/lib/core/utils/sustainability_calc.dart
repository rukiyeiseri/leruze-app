class SustainabilityCalc {
  // Approximate multipliers per TL spent, based on category lifecycle data
  static const _waterMultipliers = {
    'Giyim': 2.1,
    'Teknoloji': 1.5,
    'Gıda & Market': 0.13,
    'Ulaşım': 0.05,
    'Enerji': 0.08,
    'Sağlık': 0.20,
    'Eğlence': 0.30,
    'Eğitim': 0.10,
    'Diğer': 0.50,
  };

  static const _carbonMultipliers = {
    'Giyim': 0.010,
    'Teknoloji': 0.008,
    'Gıda & Market': 0.0009,
    'Ulaşım': 0.005,
    'Enerji': 0.012,
    'Sağlık': 0.003,
    'Eğlence': 0.004,
    'Eğitim': 0.001,
    'Diğer': 0.003,
  };

  static const _landMultipliers = {
    'Giyim': 0.0030,
    'Teknoloji': 0.0020,
    'Gıda & Market': 0.0005,
    'Ulaşım': 0.0001,
    'Enerji': 0.0002,
    'Sağlık': 0.0008,
    'Eğlence': 0.0010,
    'Eğitim': 0.0003,
    'Diğer': 0.0010,
  };

  static double water(String category, double amount) =>
      (_waterMultipliers[category] ?? 0.5) * amount;

  static double carbon(String category, double amount) =>
      (_carbonMultipliers[category] ?? 0.003) * amount;

  static double land(String category, double amount) =>
      (_landMultipliers[category] ?? 0.001) * amount;

  static String formatWater(double litres) {
    if (litres >= 1000) return '${(litres / 1000).toStringAsFixed(1)} m³';
    return '${litres.toStringAsFixed(0)} L';
  }

  static String formatCarbon(double kg) => '${kg.toStringAsFixed(1)} kg';

  static String formatLand(double m2) => '${m2.toStringAsFixed(1)} m²';
}
