import 'package:arab_contracts/core/helpers/app_constants.dart';
import 'package:arab_contracts/core/helpers/shared_pref_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit() : super(const OnboardingInitial());

  int _currentPage = 0;
  int get currentPage => _currentPage;

  void changePage(int index) {
    _currentPage = index;
    emit(OnboardingPageChanged(index));
  }

  Future<void> completeOnboarding() async {
    await SharedPrefHelper.setData(AppConstants.onboardingDone, true);
    emit(const OnboardingCompleted());
  }
}
