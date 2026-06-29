import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/signing/data/models/signing_contract_model.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_cubit.dart';
import 'package:arab_contracts/features/signing/presentation/cubit/signing_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Step 4 of the signing flow.
/// Displays the full contract in read-only mode for the second party to review
/// before proceeding to sign.
class SecondPartyReviewView extends StatelessWidget {
  const SecondPartyReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<SigningCubit, SigningState>(
      builder: (context, state) {
        if (state is! SigningSecondPartyReview) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.brandPurple),
            ),
          );
        }

        final contract = state.contract;

        return BlocListener<SigningCubit, SigningState>(
          listener: (context, state) {
            if (state is SigningSecondParty) {
              context.push('/signing/sign-second');
            }
          },
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
              appBar: AppBar(
                backgroundColor: isDark ? AppColors.slate900 : AppColors.white,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back,
                      color: isDark ? AppColors.white : AppColors.slate900),
                  onPressed: () => context.pop(),
                ),
                title: Text(
                  'مراجعة وتوقيع الطرف الثاني',
                  style: AppTextStyles.titleMedium(
                      isDark ? AppColors.white : AppColors.slate900),
                ),
                centerTitle: true,
              ),
              body: Column(
                children: [
                  // ── Progress indicator ──────────────────────────────────────
                  _SigningProgressBar(step: 4, isDark: isDark),

                  // ── Scrollable content ──────────────────────────────────────
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.all(16.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Invitation Info banner
                          _InvitationInfoBanner(isDark: isDark, partyName: contract.partyOneName),
                          vGap(16),

                          // Contract header
                          _ContractHeaderCard(
                              contract: contract, isDark: isDark),
                          vGap(16),

                          // Parties info
                          _PartiesCard(contract: contract, isDark: isDark),
                          vGap(16),

                          // First Party Signature details (if exists)
                          if (contract.firstPartySignature != null) ...[
                            _FirstPartySignaturePreviewCard(
                              signature: contract.firstPartySignature!,
                              isDark: isDark,
                            ),
                            vGap(16),
                          ],

                          // Clause section title
                          Text(
                            'بنود العقد',
                            style: AppTextStyles.titleLarge(
                                isDark ? AppColors.white : AppColors.slate900),
                          ),
                          vGap(12),

                          // Clauses list
                          ..._buildClauses(context, contract, isDark),
                          vGap(80), // space for bottom button
                        ],
                      ),
                    ),
                  ),

                  // ── Bottom CTA ──────────────────────────────────────────────
                  _ReviewBottomBar(isDark: isDark),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildClauses(
      BuildContext context, SigningContractModel c, bool isDark) {
    final clauses = c.isServices
        ? _servicesClauseTexts(c)
        : _rentClauseTexts(c);
    return clauses
        .asMap()
        .entries
        .map((e) => _ClauseCard(
              num: e.key + 1,
              title: e.value['title']!,
              content: e.value['content']!,
              isDark: isDark,
            ))
        .toList();
  }

  List<Map<String, String>> _rentClauseTexts(SigningContractModel c) {
    final f = c.formData;
    return [
      {
        'title': 'تحديد أطراف العقد',
        'content':
            'تم الاتفاق بتاريخ ${f['contract_date'] ?? c.createdDate} بين: الطرف الأول (المؤجر): ${c.partyOneName} رقم الهوية ${c.partyOneId}، والطرف الثاني (المستأجر): ${c.partyTwoName} رقم الهوية ${c.partyTwoId}.',
      },
      {
        'title': 'موضوع العقد ووصف العقار',
        'content':
            'يؤجر الطرف الأول العقار الكائن في: ${f['property_address'] ?? '—'} وهو ${f['property_type'] ?? 'شقة سكنية'} بمساحة ${f['property_area'] ?? '—'} م².',
      },
      {
        'title': 'قيمة الإيجار وطريقة السداد',
        'content':
            'يدفع الطرف الثاني مبلغ ${f['rent_value'] ?? '—'} ${f['currency'] ?? 'ج.م'} ${f['payment_frequency'] ?? 'شهرياً'} في موعد ${f['payment_due_day'] ?? '—'}.',
      },
      {
        'title': 'مدة العقد',
        'content':
            'مدة العقد ${f['contract_duration'] ?? '—'} تبدأ ${f['start_date'] ?? '—'} وتنتهي ${f['end_date'] ?? '—'}، مع إشعار ${f['notice_period_days'] ?? '30'} يوماً عند عدم التجديد.',
      },
      {
        'title': 'التأمين',
        'content':
            'يدفع الطرف الثاني تأميناً بقيمة ${f['security_deposit'] ?? '—'} ${f['currency'] ?? 'ج.م'} يُرد عند انتهاء العقد بعد التأكد من سلامة العقار.',
      },
      {
        'title': 'التزامات الطرفين',
        'content':
            'يحافظ المستأجر على العقار ويسدد الخدمات. يتحمل المؤجر الصيانة الهيكلية الرئيسية.',
      },
    ];
  }

  List<Map<String, String>> _servicesClauseTexts(SigningContractModel c) {
    final f = c.formData;
    return [
      {
        'title': 'أطراف العقد',
        'content':
            'الطرف الأول (مقدم الخدمة): ${c.partyOneName} رقم ${c.partyOneId}، والطرف الثاني (العميل): ${c.partyTwoName} رقم ${c.partyTwoId}.',
      },
      {
        'title': 'نطاق الخدمات',
        'content': f['services_description'] ?? 'كما هو متفق عليه بين الطرفين.',
      },
      {
        'title': 'المقابل المالي',
        'content':
            '${f['rent_value'] ?? '—'} ${f['currency'] ?? 'ج.م'} تُسدَّد عبر ${f['payment_method'] ?? '—'} عند ${f['payment_due_date'] ?? '—'}.',
      },
      {
        'title': 'مدة التنفيذ',
        'content':
            'تبدأ الخدمات بتاريخ ${f['start_date'] ?? '—'} لمدة ${f['services_duration'] ?? '—'}.',
      },
      {
        'title': 'الالتزامات المهنية',
        'content':
            'يلتزم مقدم الخدمة بأعلى معايير الجودة والسرية المهنية.',
      },
      {
        'title': 'التزامات العميل',
        'content':
            'يزود العميل مقدم الخدمة بكافة البيانات اللازمة ويسدد الدفعات في مواعيدها.',
      },
    ];
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ────────────────────────────────────────────────────────────────────────────

class _InvitationInfoBanner extends StatelessWidget {
  final bool isDark;
  final String partyName;
  const _InvitationInfoBanner({required this.isDark, required this.partyName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10.r),
        border:
            Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.info, size: 18.r),
          hGap(10),
          Expanded(
            child: Text(
              'أنت مدعو لتوقيع هذا العقد كطرف ثانٍ. لقد قام $partyName بالفعل بتوقيع العقد.',
              style: AppTextStyles.bodySmall(
                  isDark ? AppColors.infoTextDark : AppColors.info),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContractHeaderCard extends StatelessWidget {
  final SigningContractModel contract;
  final bool isDark;
  const _ContractHeaderCard({required this.contract, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.brandPurple,
            AppColors.brandIndigo,
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_rounded,
                  color: AppColors.white.withValues(alpha: 0.8), size: 18.r),
              hGap(8),
              Text(
                'عقود عربية',
                style: AppTextStyles.labelSmall(
                    AppColors.white.withValues(alpha: 0.8)),
              ),
            ],
          ),
          vGap(8),
          Text(
            contract.title,
            style: AppTextStyles.titleLarge(AppColors.white),
          ),
          vGap(4),
          Text(
            'رقم المرجع: ${contract.referenceCode}',
            style: AppTextStyles.labelSmall(
                AppColors.white.withValues(alpha: 0.8)),
          ),
          vGap(2),
          Text(
            'التاريخ: ${contract.createdDate}  •  الدولة: ${contract.country}',
            style: AppTextStyles.labelSmall(
                AppColors.white.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}

class _PartiesCard extends StatelessWidget {
  final SigningContractModel contract;
  final bool isDark;
  const _PartiesCard({required this.contract, required this.isDark});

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
            'أطراف العقد',
            style: AppTextStyles.titleSmall(
                isDark ? AppColors.white : AppColors.slate900),
          ),
          vGap(12),
          _PartyRow(
            label: contract.isServices ? 'مقدم الخدمة (الطرف الأول)' : 'المؤجر (الطرف الأول)',
            name: contract.partyOneName,
            idNum: contract.partyOneId,
            isDark: isDark,
            color: AppColors.brandPurple,
          ),
          Divider(
              color: isDark ? AppColors.slate700 : AppColors.slate100,
              height: 20.h),
          _PartyRow(
            label: contract.isServices ? 'العميل (الطرف الثاني)' : 'المستأجر (الطرف الثاني)',
            name: contract.partyTwoName,
            idNum: contract.partyTwoId,
            isDark: isDark,
            color: AppColors.brandIndigo,
          ),
        ],
      ),
    );
  }
}

class _PartyRow extends StatelessWidget {
  final String label;
  final String name;
  final String idNum;
  final bool isDark;
  final Color color;
  const _PartyRow({
    required this.label,
    required this.name,
    required this.idNum,
    required this.isDark,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38.r,
          height: 38.r,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.person_outline, color: color, size: 20.r),
        ),
        hGap(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: AppTextStyles.labelSmall(
                      isDark ? AppColors.slate400 : AppColors.slate500)),
              vGap(2),
              Text(name,
                  style: AppTextStyles.titleSmall(
                      isDark ? AppColors.white : AppColors.slate900)),
              Text('رقم الهوية: $idNum',
                  style: AppTextStyles.labelSmall(
                      isDark ? AppColors.slate400 : AppColors.slate500)),
            ],
          ),
        ),
      ],
    );
  }
}

class _FirstPartySignaturePreviewCard extends StatelessWidget {
  final dynamic signature;
  final bool isDark;
  const _FirstPartySignaturePreviewCard({
    required this.signature,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified, color: AppColors.success, size: 18.r),
              hGap(8),
              Text(
                'توقيع الطرف الأول معتمد',
                style: AppTextStyles.titleSmall(AppColors.success),
              ),
            ],
          ),
          vGap(10),
          Row(
            children: [
              Container(
                width: 80.w,
                height: 45.h,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.slate900 : AppColors.slate50,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                padding: EdgeInsets.all(4.r),
                child: Image.memory(
                  signature.signatureBytes,
                  fit: BoxFit.contain,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              hGap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      signature.signerName,
                      style: AppTextStyles.labelMedium(
                        isDark ? AppColors.white : AppColors.slate900,
                      ).copyWith(fontWeight: FontWeight.bold),
                    ),
                    vGap(2),
                    Text(
                      'التاريخ: ${signature.signDate}',
                      style: AppTextStyles.labelSmall(
                        isDark ? AppColors.slate400 : AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClauseCard extends StatelessWidget {
  final int num;
  final String title;
  final String content;
  final bool isDark;
  const _ClauseCard({
    required this.num,
    required this.title,
    required this.content,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
            color: isDark ? AppColors.slate700 : AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26.r,
                height: 26.r,
                decoration: BoxDecoration(
                  color: AppColors.brandPurple.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$num',
                    style: AppTextStyles.labelSmall(AppColors.brandPurple)
                        .copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              hGap(10),
              Expanded(
                child: Text(
                  title,
                  style:
                      AppTextStyles.titleSmall(AppColors.brandPurple),
                ),
              ),
            ],
          ),
          vGap(8),
          Text(
            content,
            style: AppTextStyles.bodyMedium(
              isDark ? AppColors.slate300 : AppColors.slate700,
            ).copyWith(height: 1.55),
          ),
        ],
      ),
    );
  }
}

class _ReviewBottomBar extends StatelessWidget {
  final bool isDark;
  const _ReviewBottomBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.pureBlack.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandPurple,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r)),
            elevation: 0,
          ),
          onPressed: () =>
              context.read<SigningCubit>().proceedToSecondPartySignature(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'متابعة لتوقيع العقد كطرف ثانٍ',
                style: AppTextStyles.titleSmall(AppColors.white)
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              hGap(8),
              Icon(Icons.draw_outlined, size: 20.r),
            ],
          ),
        ),
      ),
    );
  }
}

class _SigningProgressBar extends StatelessWidget {
  final int step;
  final bool isDark;
  const _SigningProgressBar({required this.step, required this.isDark});

  static const _labels = ['مراجعة', 'توقيعك', 'المشاركة', 'الطرف الثاني', 'مكتمل'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.slate900 : AppColors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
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
                      ? Icon(dotStep < step ? Icons.check : Icons.circle,
                          color: AppColors.white,
                          size: dotStep < step ? 14.r : 8.r)
                      : Text(
                          '$dotStep',
                          style: AppTextStyles.labelSmall(
                              isDark ? AppColors.slate500 : AppColors.slate400),
                        ),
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
