class SustainabilityCalc {
  static String formatWater(double litres) {
    if (litres >= 1000) return '${(litres / 1000).toStringAsFixed(1)} m³';
    return '${litres.toStringAsFixed(0)} L';
  }

  static String formatCarbon(double kg) => '${kg.toStringAsFixed(1)} kg';

  static String formatLand(double m2) => '${m2.toStringAsFixed(1)} m²';
}
