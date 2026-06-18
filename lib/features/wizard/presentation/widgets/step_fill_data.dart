import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/widgets/custom_text_feild.dart';
import 'package:arab_contracts/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_cubit.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

class StepFillData extends StatefulWidget {
  const StepFillData({super.key});

  @override
  State<StepFillData> createState() => _StepFillDataState();
}

class _StepFillDataState extends State<StepFillData> {
  final _formKey = GlobalKey<FormState>();
  final List<bool> _sectionOpen = [true, false, false, false];

  void _showNoContractsDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
            title: const Text('رصيد غير كافٍ ⚠️'),
            content: const Text(
              'لقد استهلكت جميع العقود المتاحة في خطتك الحالية. يرجى الاشتراك في إحدى خططنا المميزة أو شراء عقد إضافي لمتابعة إنشاء العقود.',
            ),
            actions: [
              TextButton(
                onPressed: () => context.pop(),
                child: Text(
                  'إغلاق',
                  style: AppTextStyles.labelMedium(isDark ? AppColors.slate400 : AppColors.slate600),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                   backgroundColor: AppColors.brandPurple,
                   foregroundColor: AppColors.white,
                ),
                onPressed: () {
                  context.pop(); // Close dialog
                  context.go('/home?tab=2'); // Go to Prices tab
                },
                child: const Text('ترقية الاشتراك'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleSection(int index) {
    setState(() {
      for (int i = 0; i < _sectionOpen.length; i++) {
        if (i == index) {
          _sectionOpen[i] = !_sectionOpen[i];
        } else {
          _sectionOpen[i] = false; // Close others for clean single-accordion style
        }
      }
    });
  }

  Future<void> _selectDate(BuildContext context, String formKey, WizardCubit cubit) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandPurple, // Header background color
              onPrimary: AppColors.white,
              onSurface: AppColors.slate800,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final formattedDate = DateFormat('yyyy/MM/dd').format(picked);
      cubit.updateFormValue(formKey, formattedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? AppColors.slate300 : AppColors.slate700;

    return BlocBuilder<WizardCubit, WizardState>(
      builder: (context, state) {
        final cubit = context.read<WizardCubit>();
        final isServices = state.selectedContractType == 'services';

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Meta info indicator
              Row(
                children: [
                  Text(
                    'الدولة: ',
                    style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
                  ),
                  Text(
                    state.selectedCountry == 'EG' ? 'مصر' : state.selectedCountry,
                    style: AppTextStyles.labelSmall(AppColors.brandPurple).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  hGap(10),
                  Text(
                    '|  نوع العقد: ',
                    style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
                  ),
                  Text(
                    isServices ? 'عقد خدمات عام' : 'عقد إيجار سكني',
                    style: AppTextStyles.labelSmall(AppColors.brandPurple).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              vGap(10),
              Text(
                'املأ بيانات العقد',
                style: AppTextStyles.headlineLarge(
                  isDark ? AppColors.slate50 : AppColors.slate900,
                ).copyWith(fontSize: 20.sp),
              ),
              vGap(4),
              Text(
                'أدخل المعلومات المطلوبة لإنشاء مسودة العقد القانونية',
                style: AppTextStyles.bodyMedium(
                  isDark ? AppColors.slate400 : AppColors.slate600,
                ),
              ),
              vGap(20),

              // Form content accordion list
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 20.h),
                  child: Column(
                    children: [
                      if (isServices)
                        ..._buildServicesFormSections(context, state, cubit, labelColor)
                      else
                        ..._buildRentFormSections(context, state, cubit, labelColor),
                      vGap(20),

                      // Electronic signature activator checkbox
                      Container(
                        padding: EdgeInsets.all(12.r),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.slate800 : AppColors.blue50,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: isDark ? AppColors.slate700 : AppColors.blue100,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: state.electronicSignature,
                              activeColor: AppColors.brandPurple,
                              onChanged: (val) => cubit.toggleElectronicSignature(val ?? false),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'تفعيل التوقيع الإلكتروني',
                                    style: AppTextStyles.titleSmall(
                                      isDark ? Colors.white : AppColors.slate900,
                                    ),
                                  ),
                                  vGap(4),
                                  Text(
                                    'يتطلب هذا العقد توقيعاً من الطرف الثاني. سيتم إنشاء رابط آمن يمكنك إرساله للطرف الآخر للتوقيع.',
                                    style: AppTextStyles.bodySmall(
                                      isDark ? AppColors.slate400 : AppColors.slate600,
                                    ).copyWith(height: 1.3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Back & Submit Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.brandPurple,
                        side: const BorderSide(color: AppColors.brandPurple, width: 1.2),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      onPressed: () => cubit.previousStep(),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.arrow_back),
                          hGap(8),
                          Text(
                            'السابق',
                            style: AppTextStyles.titleSmall(AppColors.brandPurple).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  hGap(12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandPurple,
                        foregroundColor: AppColors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      onPressed: state.isGenerating
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                final subCubit = context.read<SubscriptionCubit>();
                                if (subCubit.state.planName != 'monthly' && subCubit.state.remainingContracts <= 0) {
                                  _showNoContractsDialog(context);
                                } else {
                                  cubit.generateContract();
                                }
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('يرجى تعبئة الحقول المطلوبة وتصحيح الأخطاء', textAlign: TextAlign.right),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            },
                      child: state.isGenerating
                          ? SizedBox(
                              height: 20.r,
                              width: 20.r,
                              child: const CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'معاينة العقد',
                                  style: AppTextStyles.titleSmall(AppColors.white).copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                hGap(8),
                                const Icon(Icons.remove_red_eye_outlined),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // Rent Form Section Accordions
  // ==========================================
  List<Widget> _buildRentFormSections(
    BuildContext context,
    WizardState state,
    WizardCubit cubit,
    Color labelColor,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return [
      _buildAccordionItem(
        index: 0,
        title: 'بيانات العقد الأساسية',
        icon: Icons.article_outlined,
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('عنوان العقد', labelColor),
            CustomTextFormField(
              hintText: 'مثال: عقد إيجار شقة سكنية',
              textInputType: TextInputType.text,
              initialValue: state.formData['contract_title'],
              onChanged: (val) => cubit.updateFormValue('contract_title', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('تاريخ العقد', labelColor),
            InkWell(
              onTap: () => _selectDate(context, 'contract_date', cubit),
              child: IgnorePointer(
                child: CustomTextFormField(
                  hintText: state.formData['contract_date'] ?? 'اختر التاريخ (yyyy/MM/dd)',
                  textInputType: TextInputType.none,
                  icon: Icons.calendar_today_outlined,
                  validator: (_) => (state.formData['contract_date'] ?? '').isEmpty ? 'يرجى اختيار التاريخ' : null,
                ),
              ),
            ),
            vGap(16),
            _buildFieldLabel('مدة العقد', labelColor),
            CustomTextFormField(
              hintText: 'مثال: سنة واحدة',
              textInputType: TextInputType.text,
              initialValue: state.formData['contract_duration'],
              onChanged: (val) => cubit.updateFormValue('contract_duration', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('تاريخ بدء العقد', labelColor),
            InkWell(
              onTap: () => _selectDate(context, 'start_date', cubit),
              child: IgnorePointer(
                child: CustomTextFormField(
                  hintText: state.formData['start_date'] ?? 'اختر تاريخ البدء',
                  textInputType: TextInputType.none,
                  icon: Icons.calendar_today_outlined,
                  validator: (_) => (state.formData['start_date'] ?? '').isEmpty ? 'يرجى اختيار تاريخ البدء' : null,
                ),
              ),
            ),
            vGap(16),
            _buildFieldLabel('تاريخ انتهاء العقد', labelColor),
            InkWell(
              onTap: () => _selectDate(context, 'end_date', cubit),
              child: IgnorePointer(
                child: CustomTextFormField(
                  hintText: state.formData['end_date'] ?? 'اختر تاريخ الانتهاء',
                  textInputType: TextInputType.none,
                  icon: Icons.calendar_today_outlined,
                  validator: (_) => (state.formData['end_date'] ?? '').isEmpty ? 'يرجى اختيار تاريخ الانتهاء' : null,
                ),
              ),
            ),
          ],
        ),
      ),
      vGap(12),
      _buildAccordionItem(
        index: 1,
        title: 'أطراف العقد',
        icon: Icons.people_outline,
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('اسم الطرف الأول (المؤجر)', labelColor),
            CustomTextFormField(
              hintText: 'مثال: أحمد محمد',
              textInputType: TextInputType.name,
              initialValue: state.formData['party_one_name'],
              onChanged: (val) => cubit.updateFormValue('party_one_name', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('رقم هوية الطرف الأول', labelColor),
            CustomTextFormField(
              hintText: '123456789',
              textInputType: TextInputType.number,
              initialValue: state.formData['party_one_id'],
              onChanged: (val) => cubit.updateFormValue('party_one_id', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('اسم الطرف الثاني (المستأجر)', labelColor),
            CustomTextFormField(
              hintText: 'مثال: محمود علي',
              textInputType: TextInputType.name,
              initialValue: state.formData['party_two_name'],
              onChanged: (val) => cubit.updateFormValue('party_two_name', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('رقم هوية الطرف الثاني', labelColor),
            CustomTextFormField(
              hintText: '987654321',
              textInputType: TextInputType.number,
              initialValue: state.formData['party_two_id'],
              onChanged: (val) => cubit.updateFormValue('party_two_id', val ?? ''),
            ),
          ],
        ),
      ),
      vGap(12),
      _buildAccordionItem(
        index: 2,
        title: 'تفاصيل العقار',
        icon: Icons.home_work_outlined,
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('عنوان العقار بالتفصيل', labelColor),
            CustomTextFormField(
              hintText: 'شارع الجمهورية، القاهرة',
              textInputType: TextInputType.streetAddress,
              initialValue: state.formData['property_address'],
              onChanged: (val) => cubit.updateFormValue('property_address', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('نوع العقار', labelColor),
            CustomTextFormField(
              hintText: 'مثال: شقة سكنية',
              textInputType: TextInputType.text,
              initialValue: state.formData['property_type'],
              onChanged: (val) => cubit.updateFormValue('property_type', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('مساحة العقار (متر مربع)', labelColor),
            CustomTextFormField(
              hintText: '120',
              textInputType: TextInputType.number,
              initialValue: state.formData['property_area'],
              onChanged: (val) => cubit.updateFormValue('property_area', val ?? ''),
            ),
          ],
        ),
      ),
      vGap(12),
      _buildAccordionItem(
        index: 3,
        title: 'المالية والدفع',
        icon: Icons.payments_outlined,
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('قيمة الإيجار', labelColor),
            CustomTextFormField(
              hintText: '5000',
              textInputType: TextInputType.number,
              initialValue: state.formData['rent_value'],
              onChanged: (val) => cubit.updateFormValue('rent_value', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('العملة', labelColor),
            CustomTextFormField(
              hintText: 'ج.م',
              textInputType: TextInputType.text,
              initialValue: state.formData['currency'],
              onChanged: (val) => cubit.updateFormValue('currency', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('دورية الدفع', labelColor),
            DropdownButtonFormField<String>(
              initialValue: state.formData['payment_frequency'] ?? 'شهرياً',
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? AppColors.slate800 : AppColors.lightGrey,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
              dropdownColor: isDark ? AppColors.slate800 : AppColors.white,
              style: AppTextStyles.labelLarge(isDark ? AppColors.white : AppColors.black),
              items: const [
                DropdownMenuItem(value: 'شهرياً', child: Text('شهرياً')),
                DropdownMenuItem(value: 'سنوياً', child: Text('سنوياً')),
                DropdownMenuItem(value: 'دفعة واحدة', child: Text('دفعة واحدة')),
              ],
              onChanged: (val) => cubit.updateFormValue('payment_frequency', val ?? 'شهرياً'),
            ),
            vGap(16),
            _buildFieldLabel('تاريخ استحقاق الدفع', labelColor),
            CustomTextFormField(
              hintText: 'مثال: 5 من كل شهر',
              textInputType: TextInputType.text,
              initialValue: state.formData['payment_due_day'],
              onChanged: (val) => cubit.updateFormValue('payment_due_day', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('قيمة التأمين', labelColor),
            CustomTextFormField(
              hintText: '5000',
              textInputType: TextInputType.number,
              initialValue: state.formData['security_deposit'],
              onChanged: (val) => cubit.updateFormValue('security_deposit', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('مدة الإشعار للتجديد (بالأيام)', labelColor),
            CustomTextFormField(
              hintText: '30',
              textInputType: TextInputType.number,
              initialValue: state.formData['notice_period_days'],
              onChanged: (val) => cubit.updateFormValue('notice_period_days', val ?? ''),
            ),
          ],
        ),
      ),
    ];
  }

  // ==========================================
  // Services Form Section Accordions
  // ==========================================
  List<Widget> _buildServicesFormSections(
    BuildContext context,
    WizardState state,
    WizardCubit cubit,
    Color labelColor,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return [
      _buildAccordionItem(
        index: 0,
        title: 'بيانات العقد الأساسية',
        icon: Icons.article_outlined,
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('عنوان العقد', labelColor),
            CustomTextFormField(
              hintText: 'مثال: عقد تقديم خدمات استشارية',
              textInputType: TextInputType.text,
              initialValue: state.formData['contract_title'],
              onChanged: (val) => cubit.updateFormValue('contract_title', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('تاريخ العقد', labelColor),
            InkWell(
              onTap: () => _selectDate(context, 'contract_date', cubit),
              child: IgnorePointer(
                child: CustomTextFormField(
                  hintText: state.formData['contract_date'] ?? 'اختر التاريخ (yyyy/MM/dd)',
                  textInputType: TextInputType.none,
                  icon: Icons.calendar_today_outlined,
                  validator: (_) => (state.formData['contract_date'] ?? '').isEmpty ? 'يرجى اختيار التاريخ' : null,
                ),
              ),
            ),
            vGap(16),
            _buildFieldLabel('تاريخ بدء الخدمة', labelColor),
            InkWell(
              onTap: () => _selectDate(context, 'start_date', cubit),
              child: IgnorePointer(
                child: CustomTextFormField(
                  hintText: state.formData['start_date'] ?? 'اختر تاريخ بدء الخدمة',
                  textInputType: TextInputType.none,
                  icon: Icons.calendar_today_outlined,
                  validator: (_) => (state.formData['start_date'] ?? '').isEmpty ? 'يرجى اختيار تاريخ البدء' : null,
                ),
              ),
            ),
            vGap(16),
            _buildFieldLabel('مدة تنفيذ الخدمة', labelColor),
            CustomTextFormField(
              hintText: 'مثال: 3 أشهر',
              textInputType: TextInputType.text,
              initialValue: state.formData['services_duration'],
              onChanged: (val) => cubit.updateFormValue('services_duration', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('اسم الدولة', labelColor),
            CustomTextFormField(
              hintText: 'مثال: مصر',
              textInputType: TextInputType.text,
              initialValue: state.formData['country_name'] ?? (state.selectedCountry == 'EG' ? 'مصر' : state.selectedCountry),
              onChanged: (val) => cubit.updateFormValue('country_name', val ?? ''),
            ),
          ],
        ),
      ),
      vGap(12),
      _buildAccordionItem(
        index: 1,
        title: 'أطراف الخدمة',
        icon: Icons.people_outline,
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('اسم مقدم الخدمة', labelColor),
            CustomTextFormField(
              hintText: 'مثال: شركة ABC للخدمات',
              textInputType: TextInputType.name,
              initialValue: state.formData['party_one_name'] ?? state.formData['provider_name'],
              onChanged: (val) {
                cubit.updateFormValue('party_one_name', val ?? '');
                cubit.updateFormValue('provider_name', val ?? '');
              },
            ),
            vGap(16),
            _buildFieldLabel('رقم هوية مقدم الخدمة', labelColor),
            CustomTextFormField(
              hintText: '123456',
              textInputType: TextInputType.number,
              initialValue: state.formData['party_one_id'] ?? state.formData['provider_id'],
              onChanged: (val) {
                cubit.updateFormValue('party_one_id', val ?? '');
                cubit.updateFormValue('provider_id', val ?? '');
              },
            ),
            vGap(16),
            _buildFieldLabel('اسم العميل', labelColor),
            CustomTextFormField(
              hintText: 'مثال: محمد أحمد',
              textInputType: TextInputType.name,
              initialValue: state.formData['party_two_name'] ?? state.formData['client_name'],
              onChanged: (val) {
                cubit.updateFormValue('party_two_name', val ?? '');
                cubit.updateFormValue('client_name', val ?? '');
              },
            ),
            vGap(16),
            _buildFieldLabel('رقم هوية العميل', labelColor),
            CustomTextFormField(
              hintText: '789012',
              textInputType: TextInputType.number,
              initialValue: state.formData['party_two_id'] ?? state.formData['client_id'],
              onChanged: (val) {
                cubit.updateFormValue('party_two_id', val ?? '');
                cubit.updateFormValue('client_id', val ?? '');
              },
            ),
          ],
        ),
      ),
      vGap(12),
      _buildAccordionItem(
        index: 2,
        title: 'تفاصيل الخدمات',
        icon: Icons.design_services_outlined,
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('وصف الخدمات المطلوبة', labelColor),
            CustomTextFormField(
              hintText: 'أدخل تفاصيل الخدمات ونطاق العمل المطلوب بالتفصيل...',
              textInputType: TextInputType.multiline,
              minLines: 4,
              maxLines: 10,
              initialValue: state.formData['services_description'],
              onChanged: (val) => cubit.updateFormValue('services_description', val ?? ''),
            ),
          ],
        ),
      ),
      vGap(12),
      _buildAccordionItem(
        index: 3,
        title: 'المالية والدفع',
        icon: Icons.payments_outlined,
        isDark: isDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('قيمة الخدمة الإجمالية', labelColor),
            CustomTextFormField(
              hintText: '10000',
              textInputType: TextInputType.number,
              initialValue: state.formData['rent_value'] ?? state.formData['services_value'],
              onChanged: (val) {
                cubit.updateFormValue('rent_value', val ?? '');
                cubit.updateFormValue('services_value', val ?? '');
              },
            ),
            vGap(16),
            _buildFieldLabel('العملة', labelColor),
            CustomTextFormField(
              hintText: 'ج.م',
              textInputType: TextInputType.text,
              initialValue: state.formData['currency'],
              onChanged: (val) => cubit.updateFormValue('currency', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('طريقة الدفع', labelColor),
            CustomTextFormField(
              hintText: 'مثال: تحويل بنكي',
              textInputType: TextInputType.text,
              initialValue: state.formData['payment_method'],
              onChanged: (val) => cubit.updateFormValue('payment_method', val ?? ''),
            ),
            vGap(16),
            _buildFieldLabel('موعد السداد', labelColor),
            InkWell(
              onTap: () => _selectDate(context, 'payment_due_date', cubit),
              child: IgnorePointer(
                child: CustomTextFormField(
                  hintText: state.formData['payment_due_date'] ?? 'اختر موعد السداد',
                  textInputType: TextInputType.none,
                  icon: Icons.calendar_today_outlined,
                  validator: (_) => (state.formData['payment_due_date'] ?? '').isEmpty ? 'يرجى اختيار موعد السداد' : null,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _buildFieldLabel(String label, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        label,
        style: AppTextStyles.titleSmall(color).copyWith(fontSize: 12.sp),
      ),
    );
  }

  Widget _buildAccordionItem({
    required int index,
    required String title,
    required IconData icon,
    required bool isDark,
    required Widget child,
  }) {
    final isOpen = _sectionOpen[index];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isOpen ? AppColors.brandPurple : (isDark ? AppColors.slate700 : AppColors.slate200),
          width: isOpen ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => _toggleSection(index),
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: isOpen ? AppColors.brandPurple : (isDark ? AppColors.slate400 : AppColors.slate600),
                    size: 20.r,
                  ),
                  hGap(12),
                  Expanded(
                    child: Text(
                      title,
                      style: AppTextStyles.titleSmall(
                        isOpen ? AppColors.brandPurple : (isDark ? AppColors.slate200 : AppColors.slate800),
                      ),
                    ),
                  ),
                  Icon(
                    isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: isDark ? AppColors.slate400 : AppColors.slate500,
                    size: 20.r,
                  ),
                ],
              ),
            ),
          ),
          // Content
          if (isOpen)
            Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
              child: Divider(
                color: isDark ? AppColors.slate700 : AppColors.slate200,
                height: 1,
              ),
            ),
          if (isOpen)
            Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 16.h),
              child: child,
            ),
        ],
      ),
    );
  }
}
