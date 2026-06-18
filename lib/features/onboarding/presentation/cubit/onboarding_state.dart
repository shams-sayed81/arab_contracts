part of 'onboarding_cubit.dart';

abstract class OnboardingState {
  const OnboardingState();
}

class OnboardingInitial extends OnboardingState {
  const OnboardingInitial();
}

class OnboardingPageChanged extends OnboardingState {
  final int pageIndex;
  const OnboardingPageChanged(this.pageIndex);
}

class OnboardingCompleted extends OnboardingState {
  const OnboardingCompleted();
}
