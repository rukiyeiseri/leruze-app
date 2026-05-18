abstract class OnboardingState {}

class OnboardingInitial extends OnboardingState {}

// Sayfa her kaydırıldığında yeni sayfa numarasını arayüze bildiren state
class OnboardingPageChanged extends OnboardingState {
  final int currentPage;
  OnboardingPageChanged(this.currentPage);
}

// Tanıtım bittiğinde tetiklenen state
class OnboardingCompletedState extends OnboardingState {}