import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/service/onboarding_storage_service.dart'; // Yol senin klasörüne göre güncellendi
import 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final OnboardingStorageService _storageService = OnboardingStorageService();
  
  OnboardingCubit() : super(OnboardingInitial());

  void changePage(int index) {
    emit(OnboardingPageChanged(index));
  }

  Future<void> finishOnboarding() async {
    await _storageService.completeOnboarding();
    emit(OnboardingCompletedState());
  }
}