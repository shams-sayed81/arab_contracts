import 'package:flutter_bloc/flutter_bloc.dart';

class SubscriptionState {
  final String planName; // 'free_trial', 'monthly', 'pay_per_contract'
  final int remainingContracts;
  final bool hasProfessionalPlan; // Unlocked after purchasing any paid plan

  const SubscriptionState({
    this.planName = 'free_trial',
    this.remainingContracts = 2,
    this.hasProfessionalPlan = false,
  });

  SubscriptionState copyWith({
    String? planName,
    int? remainingContracts,
    bool? hasProfessionalPlan,
  }) {
    return SubscriptionState(
      planName: planName ?? this.planName,
      remainingContracts: remainingContracts ?? this.remainingContracts,
      hasProfessionalPlan: hasProfessionalPlan ?? this.hasProfessionalPlan,
    );
  }
}

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit() : super(const SubscriptionState());

  void subscribeToMonthly() {
    emit(state.copyWith(
      planName: 'monthly',
      remainingContracts: -1, // Represents Unlimited
      hasProfessionalPlan: true,
    ));
  }

  void buyPayPerContract() {
    // If previous was free trial, set count to 1, otherwise increment
    final newCount = state.planName == 'free_trial' ? 1 : state.remainingContracts + 1;
    emit(state.copyWith(
      planName: 'pay_per_contract',
      remainingContracts: newCount,
      hasProfessionalPlan: true,
    ));
  }

  /// Explicitly unlock Professional Mode (called after any paid plan activation)
  void unlockProfessionalMode() {
    emit(state.copyWith(hasProfessionalPlan: true));
  }

  void useContract() {
    if (state.remainingContracts > 0) {
      emit(state.copyWith(remainingContracts: state.remainingContracts - 1));
    }
  }
}
