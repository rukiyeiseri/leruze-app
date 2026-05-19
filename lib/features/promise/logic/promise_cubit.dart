import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../features/auth/auth_service.dart';
import '../data/model/promise_model.dart';
import '../data/services/promise_firebase_service.dart';
import 'promise_state.dart';

class PromiseCubit extends Cubit<PromiseState> {
  static const _uuid = Uuid();

  PromiseCubit() : super(PromiseInitial());

  Future<void> loadPromises() async {
    if (AuthService.isGuest) {
      emit(PromiseLoaded([]));
      return;
    }
    final list = await PromiseFirebaseService.loadPromises();
    emit(PromiseLoaded(list));
  }

  Future<void> addPromise(String brandName) async {
    if (AuthService.isGuest) return;
    final current = state;
    final list = current is PromiseLoaded ? [...current.promises] : <Promise>[];
    final alreadyExists = list.any(
      (p) => p.brandName.toLowerCase() == brandName.toLowerCase() && !p.isKept,
    );
    if (alreadyExists) return;

    final promise = Promise(
      id: _uuid.v4(),
      brandName: brandName,
      createdAt: DateTime.now(),
    );
    list.insert(0, promise);
    emit(PromiseLoaded(list));
    await PromiseFirebaseService.addPromise(promise);
  }

  Future<void> setKept(String id, bool isKept) async {
    final current = state;
    if (current is! PromiseLoaded) return;
    final updated = current.promises
        .map((p) => p.id == id ? p.copyWith(isKept: isKept) : p)
        .toList();
    emit(PromiseLoaded(updated));
    if (!AuthService.isGuest) {
      await PromiseFirebaseService.setKept(id, isKept);
    }
  }
}
