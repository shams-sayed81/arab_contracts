import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  bool rememberMe = false;
  bool agreeToTerms = false;

  String kycStatus = 'None'; // 'None', 'Pending', 'Verified', 'Rejected'
  String? rejectionReason;
  String? kycDate;

  void toggleRememberMe(bool? value) {
    rememberMe = value ?? false;
  }

  void toggleAgreeToTerms(bool? value) {
    agreeToTerms = value ?? false;
  }

  Future<void> login({required String email, required String password}) async {
    emit(const AuthLoading());
    // Simulate API request
    await Future.delayed(const Duration(milliseconds: 1000));
    if (email.contains('@') && password.length >= 6) {
      emit(const AuthSuccess());
    } else {
      emit(const AuthError('البريد الإلكتروني أو كلمة المرور غير صالحة.'));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (!agreeToTerms) {
      emit(const AuthError('يجب الموافقة على الشروط والأحكام أولاً.'));
      return;
    }
    if (password != confirmPassword) {
      emit(const AuthError('كلمة المرور وتأكيدها غير متطابقتين.'));
      return;
    }

    emit(const AuthLoading());
    // Simulate API request
    await Future.delayed(const Duration(milliseconds: 1000));
    emit(OtpSentState(email));
  }

  Future<void> sendPasswordReset(String email) async {
    emit(const AuthLoading());
    // Simulate API request
    await Future.delayed(const Duration(milliseconds: 1000));
    emit(OtpSentState(email));
  }

  Future<void> verifyOtp(String otp) async {
    emit(const AuthLoading());
    // Simulate API request
    await Future.delayed(const Duration(milliseconds: 1000));
    if (otp == '1234' || otp.length == 4) {
      emit(const OtpVerifiedState());
    } else {
      emit(const AuthError('رمز التحقق غير صحيح. حاول مرة أخرى.'));
    }
  }

  Future<void> submitKyc({
    required String idFront,
    required String idBack,
    String? selfie,
  }) async {
    emit(const AuthLoading());
    // Simulate API upload and review request
    await Future.delayed(const Duration(milliseconds: 1500));
    
    kycStatus = 'Pending';
    kycDate = DateTime.now().toString().substring(0, 10);
    rejectionReason = null;
    
    emit(const KycSubmittedState());
    emit(KycStatusUpdated(kycStatus));
  }

  void setKycStatusForTesting(String status, {String? reason}) {
    kycStatus = status;
    rejectionReason = reason;
    if (status == 'Verified' || status == 'Pending' || status == 'Rejected') {
      kycDate = DateTime.now().toString().substring(0, 10);
    } else {
      kycDate = null;
    }
    emit(KycStatusUpdated(kycStatus, reason: reason));
  }
}
