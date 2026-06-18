part of 'auth_cubit.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  const AuthSuccess();
}

class AuthError extends AuthState {
  final String error;
  const AuthError(this.error);
}

class OtpSentState extends AuthState {
  final String destination;
  const OtpSentState(this.destination);
}

class OtpVerifiedState extends AuthState {
  const OtpVerifiedState();
}

class PasswordResetSentState extends AuthState {
  const PasswordResetSentState();
}

class KycStatusUpdated extends AuthState {
  final String status;
  final String? reason;
  const KycStatusUpdated(this.status, {this.reason});
}

class KycSubmittedState extends AuthState {
  const KycSubmittedState();
}
