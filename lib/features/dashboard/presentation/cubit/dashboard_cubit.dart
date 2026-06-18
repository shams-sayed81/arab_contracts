import 'package:flutter_bloc/flutter_bloc.dart';

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit() : super(const DashboardInitial());

  void loadDashboardData() {
    emit(const DashboardLoading());
    // Simulate reading local database/API
    emit(const DashboardSuccess(
      userName: 'shams sayed',
      totalContracts: 0,
      completedContracts: 0,
      draftsCount: 0,
      remainingContracts: 2,
    ));
  }
}
