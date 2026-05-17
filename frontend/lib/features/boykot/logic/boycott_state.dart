import '../data/model/boycott_brand_model.dart';

abstract class BoycottState {}

class BoycottInitial extends BoycottState {}

class BoycottLoading extends BoycottState {}

class BoycottLoaded extends BoycottState {
  final List<BoycottBrand> brands;
  final Set<String> _brandNamesLower;

  BoycottLoaded(this.brands)
      : _brandNamesLower =
            brands.map((b) => b.brandName.toLowerCase().trim()).toSet();

  bool isBoycotted(String brandName) =>
      _brandNamesLower.contains(brandName.toLowerCase().trim());

  BoycottBrand? getBrand(String brandName) {
    final lower = brandName.toLowerCase().trim();
    try {
      return brands.firstWhere(
          (b) => b.brandName.toLowerCase().trim() == lower);
    } catch (_) {
      return null;
    }
  }
}

class BoycottError extends BoycottState {
  final String message;
  BoycottError(this.message);
}
