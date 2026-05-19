import '../data/model/promise_model.dart';

abstract class PromiseState {}

class PromiseInitial extends PromiseState {}

class PromiseLoaded extends PromiseState {
  final List<Promise> promises;
  PromiseLoaded(this.promises);
}
