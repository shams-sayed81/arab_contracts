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
import 'package:arab_contracts/features/signing/data/models/signing_contract_model.dart';
import 'package:arab_contracts/features/signing/presentation/views/contract_review_view.dart';
import 'package:arab_contracts/features/signing/presentation/views/first_party_sign_view.dart';
import 'package:arab_contracts/features/signing/presentation/views/share_contract_view.dart';
import 'package:arab_contracts/features/signing/presentation/views/second_party_review_view.dart';
import 'package:arab_contracts/features/signing/presentation/views/second_party_sign_view.dart';
import 'package:arab_contracts/features/signing/presentation/views/contract_completed_view.dart';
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
    GoRoute(
      path: '/signing/review',
      builder: (context, state) {
        final signingContract = state.extra as SigningContractModel;
        return ContractReviewView(contract: signingContract);
      },
    ),
    GoRoute(
      path: '/signing/sign-first',
      builder: (context, state) => const FirstPartySignView(),
    ),
    GoRoute(
      path: '/signing/share',
      builder: (context, state) => const ShareContractView(),
    ),
    GoRoute(
      path: '/signing/second-party-review',
      builder: (context, state) => const SecondPartyReviewView(),
    ),
    GoRoute(
      path: '/signing/sign-second',
      builder: (context, state) => const SecondPartySignView(),
    ),
    GoRoute(
      path: '/signing/completed',
      builder: (context, state) => const ContractCompletedView(),
    ),
  ];
}
