class PriceFormatter {
  PriceFormatter._();
  static String compact(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M ₺';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K ₺';
    return '${v.toStringAsFixed(0)} ₺';
  }

  static String compactLabel(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(0)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}K';
    return v.toStringAsFixed(0);
  }
}
