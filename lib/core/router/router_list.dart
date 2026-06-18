import 'package:arab_contracts/features/auth/presentation/views/forgot_password_view.dart';
import 'package:arab_contracts/features/auth/presentation/views/login_view.dart';
import 'package:arab_contracts/features/auth/presentation/views/register_view.dart';
import 'package:arab_contracts/features/auth/presentation/views/verification_view.dart';
import 'package:arab_contracts/features/auth/presentation/views/identity_verification_view.dart';
import 'package:arab_contracts/features/dashboard/presentation/cubit/contracts_cubit.dart';
import 'package:arab_contracts/features/dashboard/presentation/views/contract_details_view.dart';
import 'package:arab_contracts/features/home/presentation/views/home_nav_shell.dart';
import 'package:arab_contracts/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:arab_contracts/features/splash/presentation/views/splash_view.dart';
import 'package:arab_contracts/features/wizard/presentation/views/wizard_view.dart';
import 'package:arab_contracts/features/wizard/presentation/views/pdf_preview_view.dart';
import 'package:arab_contracts/features/wizard/presentation/views/create_mode_view.dart';
import 'package:arab_contracts/features/wizard/presentation/views/professional_editor_view.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';
import 'package:arab_contracts/features/subscription/presentation/views/plan_selection_view.dart';
import 'package:go_router/go_router.dart';

class RoutesList {
  static final List<RouteBase> all = [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashView(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingView(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginView(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterView(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordView(),
    ),
    GoRoute(
      path: '/verify',
      builder: (context, state) {
        final destination = (state.extra as String?) ?? 'example@email.com';
        return VerificationView(destination: destination);
      },
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) {
        final tabIndex = int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0;
        return HomeNavShell(initialIndex: tabIndex);
      },
    ),
    GoRoute(
      path: '/wizard',
      builder: (context, state) => const WizardView(),
    ),
    GoRoute(
      path: '/contract-details',
      builder: (context, state) {
        final contract = state.extra as ContractModel;
        return ContractDetailsView(contract: contract);
      },
    ),
    GoRoute(
      path: '/kyc',
      builder: (context, state) => const IdentityVerificationView(),
    ),
    GoRoute(
      path: '/pdf-preview',
      builder: (context, state) {
        final wizardState = state.extra as WizardState;
        return PdfPreviewView(state: wizardState);
      },
    ),
    GoRoute(
      path: '/create-mode',
      builder: (context, state) => const CreateModeView(),
    ),
    GoRoute(
      path: '/professional-editor',
      builder: (context, state) => const ProfessionalEditorView(),
    ),
    GoRoute(
      path: '/plan-selection',
      builder: (context, state) => const PlanSelectionView(),
    ),
  ];
}
