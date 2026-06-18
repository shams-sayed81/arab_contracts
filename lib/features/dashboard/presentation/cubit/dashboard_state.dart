part of 'dashboard_cubit.dart';

abstract class DashboardState {
  const DashboardState();
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardSuccess extends DashboardState {
  final String userName;
  final int totalContracts;
  final int completedContracts;
  final int draftsCount;
  final int remainingContracts;

  const DashboardSuccess({
    required this.userName,
    required this.totalContracts,
    required this.completedContracts,
    required this.draftsCount,
    required this.remainingContracts,
  });
}
