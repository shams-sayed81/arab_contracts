import 'dart:typed_data';
import 'package:dotted_border/dotted_border.dart';
import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/widgets/signature_dialog.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_cubit.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class StepSuccessPreview extends StatelessWidget {
  const StepSuccessPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();
        final isServices = state.selectedContractType == 'services';

        final String contractTitle = state.formData['contract_title'] ?? 
            (isServices ? 'عقد تقديم خدمات استشارية' : 'عقد إيجار شقة سكنية');
        final String country = state.formData['country_name'] ?? 
            (state.selectedCountry == 'EG' ? 'مصر' : state.selectedCountry);

        return Column(
          children: [
            // 1. Success Header Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, color: AppColors.white, size: 16.r),
                  ),
                  hGap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تم إنشاء العقد بنجاح!',
                          style: AppTextStyles.labelMedium(AppColors.success),
                        ),
                        Text(
                          'رقم المرجع: ${state.referenceCode}',
                          style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            vGap(16),

            // 2. Scrollable Legal Clauses Sheet
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.slate800 : AppColors.slate50,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: isDark ? AppColors.slate700 : AppColors.slate200,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: ListView(
                    padding: EdgeInsets.all(16.r),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Document Metadata Header
                      Center(
                        child: Text(
                          contractTitle,
                          style: AppTextStyles.headlineMedium(
                            isDark ? AppColors.white : AppColors.slate900,
                          ).copyWith(fontSize: 16.sp),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      vGap(10),
                      _buildMetaInfoTable(isDark, state, country, isServices),
                      vGap(16),
                      Divider(color: isDark ? AppColors.slate700 : AppColors.slate200),
                      vGap(10),

                      // Dynamic Clause Render List
                      if (isServices)
                        ..._buildServicesClauses(isDark, state, country)
                      else
                        ..._buildRentClauses(isDark, state, country),
                    ],
                  ),
                ),
              ),
            ),
            vGap(16),
            
            // Signatures Section Title
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'توقيع أطراف العقد',
                style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
              ),
            ),
            vGap(10),
            
            // Signature Boxes
            Row(
              children: [
                Expanded(
                  child: _buildSignatureBox(
                    context: context,
                    isDark: isDark,
                    title: isServices ? 'توقيع مقدم الخدمة' : 'توقيع المؤجر',
                    signerName: state.partyOneName,
                    signDate: state.partyOneDate,
                    signatureBytes: state.partyOneSignature,
                    onSign: () => _openSignatureDialog(
                      context: context,
                      cubit: cubit,
                      title: isServices ? 'توقيع مقدم الخدمة' : 'توقيع المؤجر',
                      initialName: state.partyOneName ?? state.formData['party_one_name'],
                      isPartyOne: true,
                    ),
                    onClear: () => cubit.clearPartyOneSignature(),
                  ),
                ),
                hGap(12),
                Expanded(
                  child: _buildSignatureBox(
                    context: context,
                    isDark: isDark,
                    title: isServices ? 'توقيع العميل' : 'توقيع المستأجر',
                    signerName: state.partyTwoName,
                    signDate: state.partyTwoDate,
                    signatureBytes: state.partyTwoSignature,
                    onSign: () => _openSignatureDialog(
                      context: context,
                      cubit: cubit,
                      title: isServices ? 'توقيع العميل' : 'توقيع المستأجر',
                      initialName: state.partyTwoName ?? state.formData['party_two_name'],
                      isPartyOne: false,
                    ),
                    onClear: () => cubit.clearPartyTwoSignature(),
                  ),
                ),
              ],
            ),
            vGap(16),

            // 3. Legal Disclaimer Checkbox Card
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: isDark ? AppColors.disclaimerBgDark : AppColors.disclaimerBgLight,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isDark ? AppColors.disclaimerBorderDark : AppColors.disclaimerBorderLight.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.gavel,
                        color: AppColors.disclaimerIcon,
                        size: 20.r,
                      ),
                      hGap(10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'إخلاء المسؤولية القانونية',
                              style: AppTextStyles.titleSmall(
                                 isDark ? AppColors.disclaimerTextDark : AppColors.disclaimerTextLight,
                              ),
                            ),
                            vGap(4),
                            Text(
                              'جميع العقود المقدمة هي نماذج استرشادية ولا تغني عن استشارة قانونية متخصصة. ننصح بمراجعة محامٍ مختص قبل التوقيع على أي عقد.',
                              style: AppTextStyles.bodySmall(
                                isDark ? AppColors.slate400 : AppColors.slate600,
                              ).copyWith(height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  vGap(8),
                  Row(
                    children: [
                      Checkbox(
                        value: state.disclaimerAccepted,
                        activeColor: AppColors.disclaimerIcon,
                        onChanged: (val) => cubit.toggleDisclaimer(val ?? false),
                      ),
                      Text(
                        'أوافق على إخلاء المسؤولية',
                        style: AppTextStyles.bodyMedium(
                          isDark ? AppColors.white : AppColors.slate900,
                      ).copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            vGap(16),

            // 4. Action buttons
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 54.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPurple,
                      foregroundColor: AppColors.white,
                      disabledBackgroundColor: AppColors.brandPurple.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: !state.disclaimerAccepted
                        ? null
                        : () {
                            if (state.partyOneSignature == null || state.partyTwoSignature == null) {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  final isDark = Theme.of(context).brightness == Brightness.dark;
                                  return Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: AlertDialog(
                                      backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
                                      title: const Text('توقيعات ناقصة'),
                                      content: const Text('تنبيه: لم يتم استكمال جميع التوقيعات على العقد. هل ترغب في المتابعة إلى المعاينة وحفظ العقد بدون توقيعات؟'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: Text(
                                            'تراجع',
                                            style: AppTextStyles.labelMedium(isDark ? AppColors.slate400 : AppColors.slate600),
                                          ),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.brandPurple,
                                            foregroundColor: AppColors.white,
                                          ),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            context.push('/pdf-preview', extra: state);
                                          },
                                          child: const Text('متابعة'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            } else {
                              context.push('/pdf-preview', extra: state);
                            }
                          },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'إتمام ومعاينة PDF',
                           style: AppTextStyles.titleSmall(AppColors.white).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        hGap(8),
                        const Icon(Icons.picture_as_pdf),
                      ],
                    ),
                  ),
                ),
                vGap(6),
                TextButton(
                  onPressed: () {
                    cubit.resetWizard();
                    context.go('/home?tab=1');
                  },
                  child: Text(
                    'عرض العقد في لوحة التحكم',
                    style: AppTextStyles.bodyMedium(AppColors.brandPurple).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetaInfoTable(bool isDark, WizardState state, String country, bool isServices) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : AppColors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildMetaCell(
            isDark: isDark,
            label: 'نوع العقد',
            value: isServices ? 'عقد خدمات عام' : 'عقد إيجار سكني',
          ),
          _buildMetaCell(
            isDark: isDark,
            label: 'الدولة',
            value: country,
          ),
          _buildMetaCell(
            isDark: isDark,
            label: 'رقم المرجع',
            value: state.referenceCode,
          ),
        ],
      ),
    );
  }

  Widget _buildMetaCell({required bool isDark, required String label, required String value}) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall(isDark ? AppColors.slate500 : AppColors.slate400),
        ),
        vGap(4),
        Text(
          value,
          style: AppTextStyles.labelSmall(isDark ? AppColors.white : AppColors.slate800).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // Rent Clauses Card Generators
  // ==========================================
  List<Widget> _buildRentClauses(bool isDark, WizardState state, String country) {
    final String date = state.formData['contract_date'] ?? '2026/06/18';
    final String start = state.formData['start_date'] ?? '2026/06/18';
    final String end = state.formData['end_date'] ?? '2027/06/17';
    final String duration = state.formData['contract_duration'] ?? 'سنة واحدة';
    
    final String landlord = state.formData['party_one_name'] ?? 'الطرف الأول';
    final String landlordId = state.formData['party_one_id'] ?? '123456';
    final String tenant = state.formData['party_two_name'] ?? 'الطرف الثاني';
    final String tenantId = state.formData['party_two_id'] ?? '987654';

    final String address = state.formData['property_address'] ?? 'عنوان العقار';
    final String area = state.formData['property_area'] ?? '100';
    final String type = state.formData['property_type'] ?? 'شقة سكنية';

    final String rent = state.formData['rent_value'] ?? '5000';
    final String currency = state.formData['currency'] ?? 'ج.م';
    final String due = state.formData['payment_due_day'] ?? '5 من كل شهر';
    final String freq = state.formData['payment_frequency'] ?? 'شهرياً';
    final String deposit = state.formData['security_deposit'] ?? '5000';
    final String notice = state.formData['notice_period_days'] ?? '30';

    return [
      _buildClauseCard(
        isDark: isDark,
        num: 1,
        title: 'تحديد أطراف العقد',
        content: 'تم الاتفاق بتاريخ $date بين كل من: الطرف الأول (المؤجر): $landlord ويحمل هوية رقم $landlordId، والطرف الثاني (المستأجر): $tenant ويحمل هوية رقم $tenantId.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 2,
        title: 'موضوع العقد ووصف العقار',
        content: 'يقر الطرف الأول بتأجير العقار الكائن في: $address وهو عبارة عن $type بمساحة إجمالية تبلغ $area متر مربع.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 3,
        title: 'قيمة الإيجار وطريقة السداد',
        content: 'يلتزم الطرف الثاني بدفع مبلغ إيجار قدره $rent $currency ($freq)، ويتم السداد في موعد أقصاه $due.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 4,
        title: 'مدة العقد والانتهاء',
        content: 'مدة هذا العقد $duration تبدأ من تاريخ $start وتنتهي في $end، ويتجدد تلقائياً ما لم يخطر أحد الطرفين الآخر برغبته في عدم التجديد قبل $notice يوماً من انتهاء العقد.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 5,
        title: 'التأمين',
        content: 'يلتزم الطرف الثاني بدفع تأمين قدره $deposit $currency يُرد له عند انتهاء العقد بعد التأكد من سلامة العقار وخلوه من أي تلفيات.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 6,
        title: 'التزامات المستأجر',
        content: 'يلتزم الطرف الثاني بالمحافظة على العقار وعدم إجراء أي تعديلات دون موافقة خطية من الطرف الأول، ودفع فواتير الخدمات (كهرباء، مياه، غاز).',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 7,
        title: 'الصيانة والإصلاحات',
        content: 'يتحمل الطرف الأول تكاليف الصيانة الرئيسية والإصلاحات الهيكلية، بينما يتحمل الطرف الثاني الصيانة العادية والأضرار الناتجة عن سوء الاستخدام.',
      ),
    ];
  }

  // ==========================================
  // Services Clauses Card Generators
  // ==========================================
  List<Widget> _buildServicesClauses(bool isDark, WizardState state, String country) {
    final String date = state.formData['contract_date'] ?? '2026/06/18';
    final String start = state.formData['start_date'] ?? '2026/06/18';
    final String duration = state.formData['services_duration'] ?? '3 أشهر';
    
    final String provider = state.formData['party_one_name'] ?? 'مقدم الخدمة';
    final String providerId = state.formData['party_one_id'] ?? '123456';
    final String client = state.formData['party_two_name'] ?? 'العميل';
    final String clientId = state.formData['party_two_id'] ?? '789012';

    final String desc = state.formData['services_description'] ?? 'تقديم خدمات استشارية وتطويرية حسب الاتفاق.';
    final String val = state.formData['rent_value'] ?? '10000';
    final String currency = state.formData['currency'] ?? 'ج.م';
    final String method = state.formData['payment_method'] ?? 'تحويل بنكي';
    final String due = state.formData['payment_due_date'] ?? 'عند التسليم';

    return [
      _buildClauseCard(
        isDark: isDark,
        num: 1,
        title: 'أطراف العقد',
        content: 'تم الاتفاق بتاريخ $date بين كل من: الطرف الأول (مقدم الخدمة): $provider ويحمل سجل تجاري/هوية رقم $providerId، والطرف الثاني (العميل): $client ويحمل هوية رقم $clientId.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 2,
        title: 'وصف الخدمات ونطاق العمل',
        content: 'يلتزم الطرف الأول بتقديم الخدمات التالية للطرف الثاني: $desc',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 3,
        title: 'قيمة الخدمة وطريقة الدفع',
        content: 'يلتزم الطرف الثاني بدفع مبلغ إجمالي قدره $val $currency، ويتم السداد عن طريق ($method) في موعد أقصاه $due.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 4,
        title: 'مدة التنفيذ والبدء',
        content: 'يبدأ هذا العقد من تاريخ $start ويسري طوال فترة تنفيذ الخدمات والمحددة بـ ($duration) من تاريخ البدء.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 5,
        title: 'التزامات مقدم الخدمة',
        content: 'يلتزم مقدم الخدمة بأداء الخدمات بأعلى معايير الجودة والمهنية، والحفاظ على سرية معلومات العميل وعدم إفشائها لأي طرف ثالث.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 6,
        title: 'التزامات العميل',
        content: 'يلتزم العميل بتزويد مقدم الخدمة بكافة البيانات والمعلومات اللازمة لتسهيل أداء العمل، وسداد الدفعات المالية في مواعيدها المحددة دون تأخير.',
      ),
    ];
  }

  Widget _buildClauseCard({
    required bool isDark,
    required int num,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : AppColors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isDark ? AppColors.slate700 : AppColors.slate200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'البند $num: $title',
            style: AppTextStyles.titleSmall(AppColors.brandPurple),
          ),
          vGap(8),
          Text(
            content,
            style: AppTextStyles.bodyMedium(
              isDark ? AppColors.slate300 : AppColors.slate700,
            ).copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSignatureBox({
    required BuildContext context,
    required bool isDark,
    required String title,
    required String? signerName,
    required String? signDate,
    required Uint8List? signatureBytes,
    required VoidCallback onSign,
    required VoidCallback onClear,
  }) {
    final hasSigned = signatureBytes != null;

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: hasSigned 
              ? AppColors.brandPurple 
              : (isDark ? AppColors.slate700 : AppColors.slate200),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTextStyles.labelMedium(isDark ? AppColors.slate300 : AppColors.slate700).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          vGap(8),
          if (hasSigned) ...[
            Container(
              height: 60.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? AppColors.slate800 : AppColors.slate50,
                borderRadius: BorderRadius.circular(6.r),
              ),
              padding: EdgeInsets.all(4.r),
              child: Image.memory(
                signatureBytes,
                fit: BoxFit.contain,
                color: isDark ? AppColors.white : AppColors.pureBlack,
              ),
            ),
            vGap(6),
            Text(
              signerName ?? '',
              style: AppTextStyles.labelSmall(isDark ? AppColors.white : AppColors.slate800).copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            Text(
              signDate ?? '',
              style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
            ),
            vGap(6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: onSign,
                  icon: Icon(Icons.edit, size: 14.r, color: AppColors.brandPurple),
                  label: Text(
                    'تعديل',
                    style: AppTextStyles.labelSmall(AppColors.brandPurple).copyWith(fontWeight: FontWeight.bold),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                hGap(8),
                TextButton.icon(
                  onPressed: onClear,
                  icon: Icon(Icons.delete_outline, size: 14.r, color: AppColors.error),
                  label: Text(
                    'حذف',
                    style: AppTextStyles.labelSmall(AppColors.error).copyWith(fontWeight: FontWeight.bold),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ] else ...[
            GestureDetector(
              onTap: onSign,
              child: Container(
                height: 100.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.slate800 : AppColors.slate50,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: DottedBorder(
                  options: RoundedRectDottedBorderOptions(
                    radius: Radius.circular(8.r),
                    color: isDark ? AppColors.slate600 : AppColors.slate300,
                    strokeWidth: 1.0,
                    dashPattern: const [4, 4],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.draw_outlined,
                          color: isDark ? AppColors.slate400 : AppColors.slate500,
                          size: 24.r,
                        ),
                        vGap(4),
                        Text(
                          'إضافة توقيع',
                          style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate600).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openSignatureDialog({
    required BuildContext context,
    required WizardCubit cubit,
    required String title,
    required String? initialName,
    required bool isPartyOne,
  }) {
    showDialog<SignatureResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return SignatureDialog(
          title: title,
          initialName: initialName,
        );
      },
    ).then((result) {
      if (result != null) {
        if (isPartyOne) {
          cubit.savePartyOneSignature(
            signature: result.signatureBytes,
            name: result.signerName,
            date: result.signDate,
          );
        } else {
          cubit.savePartyTwoSignature(
            signature: result.signatureBytes,
            name: result.signerName,
            date: result.signDate,
          );
        }
      }
    });
  }
}
