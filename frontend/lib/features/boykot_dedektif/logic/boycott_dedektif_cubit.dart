import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/services/boycott_dedektif_service.dart';
import 'boycott_dedektif_state.dart';

class BoycottDedektifCubit extends Cubit<BoycottDedektifState> {
  final BoycottDedektifService _service;

  BoycottDedektifCubit({BoycottDedektifService? service})
      : _service = service ?? BoycottDedektifService(),
        super(BoycottDedektifInitial());

  Future<void> loadBrands() async {
    emit(BoycottDedektifLoading());
    try {
      final brands = await _service.loadBrands();
      emit(BoycottDedektifLoaded(brands));
    } catch (e) {
      emit(BoycottDedektifError('Dedektif verisi yüklenemedi: $e'));
    }
  }
}
