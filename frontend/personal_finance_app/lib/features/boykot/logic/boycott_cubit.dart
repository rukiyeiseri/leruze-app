import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/services/boycott_service.dart';
import 'boycott_state.dart';

class BoycottCubit extends Cubit<BoycottState> {
  final BoycottService _service;

  BoycottCubit({BoycottService? service})
      : _service = service ?? BoycottService(),
        super(BoycottInitial());

  Future<void> loadBrands() async {
    emit(BoycottLoading());
    try {
      final brands = await _service.loadBrands();
      emit(BoycottLoaded(brands));
    } catch (e) {
      emit(BoycottError('Boycott data could not be loaded: $e'));
    }
  }
}
