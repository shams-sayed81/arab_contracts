import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_cubit.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Step 3 of the signing flow.
///
/// Displays contract status and a placeholder UI for the secure invitation link.
/// The link is NOT generated here — it is a TODO for backend integration.
///
/// TODO Backend: After first party signs, call SigningRepository.generateInvitationLink()
/// to get [ContractInvitationModel.invitationLink] from the server.
/// Once the link is available, update the cubit state and this screen will
/// automatically display it and enable the Copy/Share buttons.
class ShareContractView extends StatelessWidget {
  const ShareContractView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<SigningCubit, SigningState>(
      builder: (context, state) {
        if (state is! SigningSharing) {
          return const SizedBox.shrink();
        }
        final contract = state.contract;
        final invitation = state.invitation;
        final hasLink = invitation.hasLink;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor:
                isDark ? AppColors.slate900 : AppColors.slate50,
            appBar: AppBar(
              backgroundColor:
                  isDark ? AppColors.slate900 : AppColors.white,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back,
                    color: isDark ? AppColors.white : AppColors.slate900),
                onPressed: () => context.go('/home'),
              ),
              title: Text(
                'مشاركة العقد',
                style: AppTextStyles.titleMedium(
                    isDark ? AppColors.white : AppColors.slate900),
              ),
              centerTitle: true,
            ),
            body: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.all(16.r),
              child: Column(
                children: [
                  _ShareProgressBar(isDark: isDark),
                  vGap(20),

                  // ── First party signed ──────────────────────────────────
                  _SignedBadge(isDark: isDark, partyName: contract.partyOneName),
                  vGap(20),

                  // ── Contract summary ────────────────────────────────────
                  _ContractSummaryCard(contract: contract, isDark: isDark),
                  vGap(20),

                  // ── Invitation link card ────────────────────────────────
                  _InvitationLinkCard(
                    isDark: isDark,
                    hasLink: hasLink,
                    link: invitation.invitationLink,
                  ),
                  vGap(16),

                  // ── Backend note ────────────────────────────────────────
                  _BackendPendingNote(isDark: isDark),
                  vGap(20),

                  // ── Action buttons ──────────────────────────────────────
                  _ShareActions(
                    isDark: isDark,
                    hasLink: hasLink,
                    link: invitation.invitationLink,
                  ),
                  vGap(20),

                  // ── Dev test button ─────────────────────────────────────
                  // TODO: Remove this in production — allows testing the second party flow locally
                  _TestSecondPartyButton(
                      isDark: isDark, contract: contract),
                  vGap(16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ────────────────────────────────────────────────────────────────────────────

class _ShareProgressBar extends StatelessWidget {
  final bool isDark;
  const _ShareProgressBar({required this.isDark});

  static const _labels = [
    'مراجعة',
    'توقيعك',
    'المشاركة',
    'الطرف الثاني',
    'مكتمل'
  ];

  @override
  Widget build(BuildContext context) {
    const step = 3;
    return Container(
      color: isDark ? AppColors.slate900 : AppColors.white,
      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 10.h),
      child: Row(
        children: List.generate(_labels.length * 2 - 1, (i) {
          if (i.isOdd) {
            final lineStep = (i ~/ 2) + 2;
            return Expanded(
              child: Container(
                height: 2.h,
                color: lineStep <= step
                    ? AppColors.brandPurple
                    : (isDark ? AppColors.slate700 : AppColors.slate200),
              ),
            );
          }
          final dotStep = (i ~/ 2) + 1;
          final isActive = dotStep <= step;
          final isCurrent = dotStep == step;
          return Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: isCurrent ? 26.r : 22.r,
                height: isCurrent ? 26.r : 22.r,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.brandPurple
                      : (isDark ? AppColors.slate700 : AppColors.slate200),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isActive
                      ? Icon(
                          dotStep < step ? Icons.check : Icons.circle,
                          color: AppColors.white,
                          size: dotStep < step ? 14.r : 8.r)
                      : Text('$dotStep',
                          style: AppTextStyles.labelSmall(
                              isDark ? AppColors.slate500 : AppColors.slate400)),
                ),
              ),
              vGap(3),
              Text(
                _labels[dotStep - 1],
                style: AppTextStyles.labelSmall(isActive
                        ? AppColors.brandPurple
                        : (isDark ? AppColors.slate600 : AppColors.slate400))
                    .copyWith(fontSize: 9),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _SignedBadge extends StatelessWidget {
  final bool isDark;
  final String partyName;
  const _SignedBadge({required this.isDark, required this.partyName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.r),
        border:
            Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: AppColors.white, size: 18.r),
          ),
          hGap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تم التوقيع بنجاح ✓',
                  style: AppTextStyles.titleSmall(AppColors.success),
                ),
                vGap(2),
                Text(
                  'وقّع $partyName على العقد. بانتظار توقيع الطرف الثاني.',
                  style: AppTextStyles.bodySmall(
                      isDark ? AppColors.slate300 : AppColors.slate600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContractSummaryCard extends StatelessWidget {
  final dynamic contract;
  final bool isDark;
  const _ContractSummaryCard(
      {required this.contract, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
            color: isDark ? AppColors.slate700 : AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            contract.title,
            style: AppTextStyles.titleSmall(
                isDark ? AppColors.white : AppColors.slate900),
          ),
          vGap(6),
          Text(
            'رقم المرجع: ${contract.referenceCode}',
            style: AppTextStyles.labelSmall(
                isDark ? AppColors.slate400 : AppColors.slate500),
          ),
          vGap(10),
          Row(
            children: [
              _StatusChip(
                  label: 'الطرف الأول: وقّع ✓', color: AppColors.success),
              hGap(8),
              _StatusChip(
                label: 'الطرف الثاني: بانتظار',
                color: AppColors.warning,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style:
            AppTextStyles.labelSmall(color).copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _InvitationLinkCard extends StatelessWidget {
  final bool isDark;
  final bool hasLink;
  final String? link;
  const _InvitationLinkCard(
      {required this.isDark, required this.hasLink, this.link});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: hasLink
              ? AppColors.brandPurple.withValues(alpha: 0.4)
              : (isDark ? AppColors.slate700 : AppColors.slate200),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.link_rounded,
                color: hasLink
                    ? AppColors.brandPurple
                    : (isDark ? AppColors.slate500 : AppColors.slate400),
                size: 20.r,
              ),
              hGap(8),
              Text(
                'رابط التوقيع الآمن',
                style: AppTextStyles.titleSmall(
                    isDark ? AppColors.white : AppColors.slate900),
              ),
            ],
          ),
          vGap(12),
          Container(
            width: double.infinity,
            padding:
                EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: isDark ? AppColors.slate900 : AppColors.slate50,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                  color: isDark ? AppColors.slate700 : AppColors.slate200),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hasLink
                        ? link!
                        : 'سيتم إنشاء الرابط من الخادم...',
                    style: hasLink
                        ? AppTextStyles.bodySmall(AppColors.brandPurple)
                            .copyWith(fontFamily: 'monospace')
                        : AppTextStyles.bodySmall(isDark
                                ? AppColors.slate500
                                : AppColors.slate400)
                            .copyWith(fontStyle: FontStyle.italic),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasLink) ...[
                  hGap(8),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: link!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('تم نسخ الرابط'),
                            duration: Duration(seconds: 2)),
                      );
                    },
                    child: Icon(Icons.copy_rounded,
                        color: AppColors.brandPurple, size: 18.r),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackendPendingNote extends StatelessWidget {
  final bool isDark;
  const _BackendPendingNote({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10.r),
        border:
            Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_outlined,
              color: AppColors.warning, size: 18.r),
          hGap(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'في انتظار الخادم',
                  style: AppTextStyles.labelMedium(AppColors.warning)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                vGap(3),
                Text(
                  'سيقوم الخادم بإنشاء رابط مشاركة آمن وفريد بعد تسجيل التوقيع. سيظهر الرابط هنا تلقائياً فور توفره.',
                  style: AppTextStyles.bodySmall(
                      isDark ? AppColors.slate400 : AppColors.slate600)
                      .copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareActions extends StatelessWidget {
  final bool isDark;
  final bool hasLink;
  final String? link;
  const _ShareActions(
      {required this.isDark, required this.hasLink, this.link});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: hasLink
                  ? AppColors.brandPurple
                  : (isDark ? AppColors.slate700 : AppColors.slate200),
              foregroundColor: AppColors.white,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r)),
              elevation: 0,
            ),
            onPressed: hasLink
                ? () {
                    // TODO: Implement native share sheet
                    // Share.share(link!, subject: 'دعوة لتوقيع العقد');
                  }
                : null,
            icon: Icon(Icons.share_rounded, size: 18.r),
            label: Text(
              'مشاركة الرابط',
              style: AppTextStyles.titleSmall(
                  hasLink ? AppColors.white : AppColors.slate500),
            ),
          ),
        ),
        hGap(10),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                  color:
                      isDark ? AppColors.slate700 : AppColors.slate300),
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r)),
            ),
            onPressed: hasLink
                ? () {
                    Clipboard.setData(ClipboardData(text: link!));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ الرابط')),
                    );
                  }
                : null,
            icon: Icon(
              Icons.copy_rounded,
              size: 18.r,
              color: hasLink
                  ? AppColors.brandPurple
                  : (isDark ? AppColors.slate600 : AppColors.slate400),
            ),
            label: Text(
              'نسخ الرابط',
              style: AppTextStyles.titleSmall(hasLink
                  ? AppColors.brandPurple
                  : (isDark ? AppColors.slate600 : AppColors.slate400)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Temporary test button for dev mode — allows navigating the second party flow
/// without a real invitation link.
/// TODO: Remove this in production.
class _TestSecondPartyButton extends StatelessWidget {
  final bool isDark;
  final dynamic contract;
  const _TestSecondPartyButton(
      {required this.isDark, required this.contract});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.slate100,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
            color: isDark ? AppColors.slate700 : AppColors.slate300,
            style: BorderStyle.solid),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bug_report_outlined,
                  color: isDark ? AppColors.slate400 : AppColors.slate500,
                  size: 16.r),
              hGap(6),
              Text(
                'وضع المطوّر — اختبار فقط',
                style: AppTextStyles.labelSmall(
                    isDark ? AppColors.slate400 : AppColors.slate500),
              ),
            ],
          ),
          vGap(8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color: isDark ? AppColors.slate600 : AppColors.slate400),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r)),
                padding: EdgeInsets.symmetric(vertical: 10.h),
              ),
              onPressed: () {
                // TODO: In production this route is opened via deep link with token
                context.read<SigningCubit>().openContractAsSecondParty(contract);
                context.push('/signing/second-party-review');
              },
              child: Text(
                'محاكاة فتح رابط الطرف الثاني',
                style: AppTextStyles.bodySmall(
                    isDark ? AppColors.slate300 : AppColors.slate600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
