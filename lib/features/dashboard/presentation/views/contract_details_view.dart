import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/dashboard/presentation/cubit/contracts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../signing/data/models/contract_signing_status.dart';
import '../../../signing/data/models/signing_contract_model.dart';
import '../../../signing/presentation/cubit/signing_cubit.dart';

class ContractDetailsView extends StatelessWidget {
  final ContractModel contract;

  const ContractDetailsView({super.key, required this.contract});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isServices = contract.type == 'services';
    final isNotCompleted = contract.signingStatus != ContractSigningStatus.completed;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
        appBar: AppBar(
          title: Text(contract.title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          actions: [
            // PDF Preview & Download
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.slate700,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('معاينة العقد PDF...', textAlign: TextAlign.right)),
                );
              },
              child: Text('معاينة PDF', style: AppTextStyles.labelSmall(AppColors.white)),
            ),
            hGap(8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تنزيل العقد PDF بنجاح', textAlign: TextAlign.right),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: Text('تحميل PDF', style: AppTextStyles.labelSmall(AppColors.white)),
            ),
            hGap(10),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Status Cards Grid
                _buildStatusGrid(isDark, contract),
                vGap(20),

                // 2. Clauses Section
                Text(
                  'بنود العقد',
                  style: AppTextStyles.headlineSmall(isDark ? Colors.white : AppColors.slate900),
                ),
                vGap(10),
                Column(
                  children: isServices
                      ? _buildServicesClauses(isDark, contract.formData, contract.country)
                      : _buildRentClauses(isDark, contract.formData, contract.country),
                ),
                vGap(24),

                // 3. Variables Grid Section
                Text(
                  'متغيرات العقد',
                  style: AppTextStyles.headlineSmall(isDark ? Colors.white : AppColors.slate900),
                ),
                vGap(10),
                _buildVariablesGrid(isDark, contract.formData),
              ],
            ),
          ),
        ),
        bottomNavigationBar: isNotCompleted
            ? Container(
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
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPurple,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      final signingContract = SigningContractModel(
                        referenceCode: contract.referenceCode,
                        title: contract.title,
                        type: contract.type,
                        country: contract.country,
                        createdDate: contract.date,
                        partyOneName: contract.formData['party_one_name'] ?? contract.formData['provider_name'] ?? 'الطرف الأول',
                        partyOneId: contract.formData['party_one_id'] ?? contract.formData['provider_id'] ?? '',
                        partyTwoName: contract.formData['party_two_name'] ?? contract.formData['client_name'] ?? 'الطرف الثاني',
                        partyTwoId: contract.formData['party_two_id'] ?? contract.formData['client_id'] ?? '',
                        formData: contract.formData,
                        signingStatus: contract.signingStatus,
                        firstPartySignature: contract.firstPartySignature,
                        secondPartySignature: contract.secondPartySignature,
                      );
                      context.read<SigningCubit>().startReview(signingContract);
                      context.push('/signing/review', extra: signingContract);
                    },
                    icon: Icon(Icons.draw_outlined, size: 20.r),
                    label: Text(
                      'بدء توقيع العقد',
                      style: AppTextStyles.titleSmall(AppColors.white).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildStatusGrid(bool isDark, ContractModel contract) {
    return Row(
      children: [
        Expanded(
          child: _buildMetaDetailCard(
            isDark: isDark,
            label: 'نوع العقد',
            value: contract.type == 'services' ? 'عقد خدمات عام' : 'عقد إيجار سكني',
          ),
        ),
        hGap(10),
        Expanded(
          child: _buildMetaDetailCard(
            isDark: isDark,
            label: 'الدولة',
            value: contract.country,
          ),
        ),
        hGap(10),
        Expanded(
          child: _buildMetaDetailCard(
            isDark: isDark,
            label: 'الحالة',
            value: contract.status,
            valueColor: AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildMetaDetailCard({
    required bool isDark,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: isDark ? AppColors.slate700 : AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSmall(isDark ? AppColors.slate500 : AppColors.slate400),
          ),
          vGap(6),
          Text(
            value,
            style: AppTextStyles.labelMedium(valueColor ?? (isDark ? AppColors.white : AppColors.slate900)),
          ),
        ],
      ),
    );
  }

  Widget _buildVariablesGrid(bool isDark, Map<String, String> formData) {
    final List<MapEntry<String, String>> variables = formData.entries.toList();

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: isDark ? AppColors.slate700 : AppColors.slate200),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 2.2,
        ),
        itemCount: variables.length,
        itemBuilder: (context, index) {
          final entry = variables[index];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _getFriendlyKeyLabel(entry.key),
                style: AppTextStyles.labelSmall(isDark ? AppColors.slate500 : AppColors.slate400),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              vGap(4),
              Text(
                entry.value,
                style: AppTextStyles.labelMedium(isDark ? AppColors.white : AppColors.slate900),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        },
      ),
    );
  }

  String _getFriendlyKeyLabel(String key) {
    switch (key) {
      case 'contract_title':
        return 'عنوان العقد (title)';
      case 'contract_date':
        return 'تاريخ العقد (contract_date)';
      case 'contract_duration':
        return 'مدة العقد (contract_duration)';
      case 'start_date':
        return 'تاريخ البدء (start_date)';
      case 'end_date':
        return 'تاريخ الانتهاء (end_date)';
      case 'party_one_name':
      case 'provider_name':
        return 'الطرف الأول (party_first_name)';
      case 'party_one_id':
      case 'provider_id':
        return 'هوية الطرف الأول (party_first_id)';
      case 'party_two_name':
      case 'client_name':
        return 'الطرف الثاني (party_second_name)';
      case 'party_two_id':
      case 'client_id':
        return 'هوية الطرف الثاني (party_second_id)';
      case 'property_address':
        return 'عنوان العقار (property_address)';
      case 'property_type':
        return 'نوع العقار (property_type)';
      case 'property_area':
        return 'مساحة العقار (property_area)';
      case 'rent_value':
      case 'services_value':
        return 'مبلغ العقد (rent_amount)';
      case 'currency':
        return 'العملة (currency)';
      case 'payment_frequency':
        return 'دورية الدفع (payment_frequency)';
      case 'payment_due_day':
      case 'payment_due_date':
        return 'تاريخ استحقاق الدفع (payment_due_date)';
      case 'security_deposit':
        return 'مبلغ التأمين (deposit_amount)';
      case 'notice_period_days':
        return 'مدة إشعار التجديد (renewal_notice_days)';
      case 'services_duration':
        return 'مدة تنفيذ الخدمة';
      case 'services_description':
        return 'وصف الخدمات';
      default:
        return key;
    }
  }

  // ==========================================
  // Rent Clauses Card Generators
  // ==========================================
  List<Widget> _buildRentClauses(bool isDark, Map<String, String> formData, String country) {
    final String date = formData['contract_date'] ?? '2026/06/18';
    final String start = formData['start_date'] ?? '2026/06/18';
    final String end = formData['end_date'] ?? '2027/06/17';
    final String duration = formData['contract_duration'] ?? 'سنة واحدة';
    
    final String landlord = formData['party_one_name'] ?? 'الطرف الأول';
    final String landlordId = formData['party_one_id'] ?? '123456';
    final String tenant = formData['party_two_name'] ?? 'الطرف الثاني';
    final String tenantId = formData['party_two_id'] ?? '987654';

    final String address = formData['property_address'] ?? 'عنوان العقار';
    final String area = formData['property_area'] ?? '100';
    final String type = formData['property_type'] ?? 'شقة سكنية';

    final String rent = formData['rent_value'] ?? '5000';
    final String currency = formData['currency'] ?? 'ج.م';
    final String due = formData['payment_due_day'] ?? '5 من كل شهر';
    final String freq = formData['payment_frequency'] ?? 'شهرياً';
    final String deposit = formData['security_deposit'] ?? '5000';
    final String notice = formData['notice_period_days'] ?? '30';

    return [
      _buildClauseCard(
        isDark: isDark,
        num: 1,
        title: 'تحديد أطراف العقد',
        importance: 'منخفض',
        content: 'تم الاتفاق بتاريخ $date بين كل من: الطرف الأول (المؤجر): $landlord ويحمل هوية رقم $landlordId، والطرف الثاني (المستأجر): $tenant ويحمل هوية رقم $tenantId.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 2,
        title: 'موضوع العقد ووصف العقار',
        importance: 'منخفض',
        content: 'يقر الطرف الأول بتأجير العقار الكائن في: $address وهو عبارة عن $type بمساحة إجمالية تبلغ $area متر مربع.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 3,
        title: 'قيمة الإيجار وطريقة السداد',
        importance: 'متوسط',
        content: 'يلتزم الطرف الثاني بدفع مبلغ إيجار قدره $rent $currency ($freq)، ويتم السداد في موعد أقصاه $due.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 4,
        title: 'مدة العقد والانتهاء',
        importance: 'منخفض',
        content: 'مدة هذا العقد $duration تبدأ من تاريخ $start وتنتهي في $end، ويتجدد تلقائياً ما لم يخطر أحد الطرفين الآخر برغبته في عدم التجديد قبل $notice يوماً من انتهاء العقد.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 5,
        title: 'التأمين',
        importance: 'متوسط',
        content: 'يلتزم الطرف الثاني بدفع تأمين قدره $deposit $currency يُرد له عند انتهاء العقد بعد التأكد من سلامة العقار وخلوه من أي تلفيات.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 6,
        title: 'التزامات المستأجر',
        importance: 'منخفض',
        content: 'يلتزم الطرف الثاني بالمحافظة على العقار وعدم إجراء أي تعديلات دون موافقة خطية من الطرف الأول، ودفع فواتير الخدمات (كهرباء، مياه، غاز).',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 7,
        title: 'الصيانة والإصلاحات',
        importance: 'منخفض',
        content: 'يتحمل الطرف الأول تكاليف الصيانة الرئيسية والإصلاحات الهيكلية، بينما يتحمل الطرف الثاني الصيانة العادية والأضرار الناتجة عن سوء الاستخدام.',
      ),
    ];
  }

  // ==========================================
  // Services Clauses Card Generators
  // ==========================================
  List<Widget> _buildServicesClauses(bool isDark, Map<String, String> formData, String country) {
    final String date = formData['contract_date'] ?? '2026/06/18';
    final String start = formData['start_date'] ?? '2026/06/18';
    final String duration = formData['services_duration'] ?? '3 أشهر';
    
    final String provider = formData['party_one_name'] ?? 'مقدم الخدمة';
    final String providerId = formData['party_one_id'] ?? '123456';
    final String client = formData['party_two_name'] ?? 'العميل';
    final String clientId = formData['party_two_id'] ?? '789012';

    final String desc = formData['services_description'] ?? 'تقديم خدمات استشارية وتطويرية حسب الاتفاق.';
    final String val = formData['rent_value'] ?? '10000';
    final String currency = formData['currency'] ?? 'ج.م';
    final String method = formData['payment_method'] ?? 'تحويل بنكي';
    final String due = formData['payment_due_date'] ?? 'عند التسليم';

    return [
      _buildClauseCard(
        isDark: isDark,
        num: 1,
        title: 'أطراف العقد',
        importance: 'منخفض',
        content: 'تم الاتفاق بتاريخ $date بين كل من: الطرف الأول (مقدم الخدمة): $provider ويحمل سجل تجاري/هوية رقم $providerId، والطرف الثاني (العميل): $client ويحمل هوية رقم $clientId.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 2,
        title: 'وصف الخدمات ونطاق العمل',
        importance: 'متوسط',
        content: 'يلتزم الطرف الأول بتقديم الخدمات التالية للطرف الثاني: $desc',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 3,
        title: 'قيمة الخدمة وطريقة الدفع',
        importance: 'متوسط',
        content: 'يلتزم الطرف الثاني بدفع مبلغ إجمالي قدره $val $currency، ويتم السداد عن طريق ($method) في موعد أقصاه $due.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 4,
        title: 'مدة التنفيذ والبدء',
        importance: 'منخفض',
        content: 'يبدأ هذا العقد من تاريخ $start ويسري طوال فترة تنفيذ الخدمات والمحددة بـ ($duration) من تاريخ البدء.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 5,
        title: 'التزامات مقدم الخدمة',
        importance: 'منخفض',
        content: 'يلتزم مقدم الخدمة بأداء الخدمات بأعلى معايير الجودة والمهنية، والحفاظ على سرية معلومات العميل وعدم إفشائها لأي طرف ثالث.',
      ),
      _buildClauseCard(
        isDark: isDark,
        num: 6,
        title: 'التزامات العميل',
        importance: 'منخفض',
        content: 'يلتزم العميل بتزويد مقدم الخدمة بكافة البيانات والمعلومات اللازمة لتسهيل أداء العمل، وسداد الدفعات المالية في مواعيدها المحددة دون تأخير.',
      ),
    ];
  }

  Widget _buildClauseCard({
    required bool isDark,
    required int num,
    required String title,
    required String importance,
    required String content,
  }) {
    final bool isMedium = importance == 'متوسط';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate900 : AppColors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: isDark ? AppColors.slate700 : AppColors.slate200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Importance Tag (Left in RTL is actually right in visual layout, so it will sit on the right of the row)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: isMedium
                  ? AppColors.warning.withValues(alpha: 0.15)
                  : AppColors.slate500.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              importance,
              style: AppTextStyles.labelSmall(isMedium ? AppColors.warning : (isDark ? AppColors.slate300 : AppColors.slate600)).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          hGap(12),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'البند $num: $title',
                  style: AppTextStyles.titleSmall(AppColors.brandPurple),
                ),
                vGap(6),
                Text(
                  content,
                  style: AppTextStyles.bodyMedium(
                    isDark ? AppColors.slate300 : AppColors.slate700,
                  ).copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
