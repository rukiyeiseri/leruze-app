import '../data/model/boycott_dedektif_brand_model.dart';

abstract class BoycottDedektifState {}

class BoycottDedektifInitial extends BoycottDedektifState {}

class BoycottDedektifLoading extends BoycottDedektifState {}

class BoycottDedektifLoaded extends BoycottDedektifState {
  final List<BoycottDedektifBrand> brands;

  BoycottDedektifLoaded(this.brands);

  List<BoycottDedektifBrand> get boycotted =>
      brands.where((b) => b.status == DedektifBrandStatus.boycotted).toList();

  List<BoycottDedektifBrand> get suspicious =>
      brands.where((b) => b.status == DedektifBrandStatus.suspicious).toList();

  List<BoycottDedektifBrand> get clean =>
      brands.where((b) => b.status == DedektifBrandStatus.clean).toList();
}

class BoycottDedektifError extends BoycottDedektifState {
  final String message;
  BoycottDedektifError(this.message);
}
