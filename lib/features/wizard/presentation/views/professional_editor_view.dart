import 'dart:typed_data';
import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/widgets/signature_dialog.dart';
import 'package:arab_contracts/features/wizard/presentation/cubit/wizard_state.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ProfessionalEditorView extends StatefulWidget {
  const ProfessionalEditorView({super.key});

  @override
  State<ProfessionalEditorView> createState() => _ProfessionalEditorViewState();
}

class _ProfessionalEditorViewState extends State<ProfessionalEditorView> {
  String _selectedCountry = 'EG';
  String _selectedType = 'rent';
  List<Map<String, String>> _clauses = [];
  bool _disclaimerAccepted = false;

  // Signatures
  Uint8List? _partyOneSignature;
  String? _partyOneName;
  String? _partyOneDate;

  Uint8List? _partyTwoSignature;
  String? _partyTwoName;
  String? _partyTwoDate;

  // Optional clauses for library
  final List<Map<String, String>> _optionalClauses = [
    {
      'title': 'بند إضافي: تسوية النزاعات والقانون الواجب التطبيق',
      'content': 'في حال حدوث أي نزاع يتعلق بهذا العقد أو تفسيره، يتم حله ودياً بين الطرفين، وفي حال تعذر ذلك، يتم إحالة النزاع إلى المحاكم المختصة بالدولة المحددة بالعقد.',
    },
    {
      'title': 'بند إضافي: القوة القاهرة والظروف الطارئة',
      'content': 'لا يعتبر أي من الطرفين مخلاً بالتزاماته إذا كان التأخير أو عدم التنفيذ ناتجاً عن ظروف قوة قاهرة خارجة عن إرادته المعقولة (مثل الكوارث الطبيعية، الحروب، القرارات السيادية).',
    },
    {
      'title': 'بند إضافي: الشرط الجزائي والتعويض عن الضرر',
      'content': 'يلتزم الطرف المخل بأي من التزامات هذا العقد بدفع مبلغ تعويضي للطرف الآخر يقدر بقيمة الضرر المباشر الفعلي الذي لحق به نتيجة هذا الإخلال.',
    },
    {
      'title': 'بند إضافي: سرية المعلومات وعدم الإفشاء',
      'content': 'يلتزم الطرفان بالمحافظة على سرية كافة المعلومات والبيانات التي يتم تبادلها خلال فترة سريان هذا العقد وعدم إفشائها لأي أطراف خارجية دون إذن خطي مسبق.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadDefaultClauses();
  }

  void _loadDefaultClauses() {
    setState(() {
      _clauses = _selectedType == 'services'
          ? _buildServicesClausesDefault()
          : _buildRentClausesDefault();
    });
  }

  List<Map<String, String>> _buildRentClausesDefault() {
    return [
      {
        'title': 'البند الأول: تحديد أطراف العقد',
        'content': 'تم الاتفاق بين كل من: الطرف الأول (المؤجر) ويحمل هوية رقم 123456، والطرف الثاني (المستأجر) ويحمل هوية رقم 987654.',
      },
      {
        'title': 'البند الثاني: موضوع العقد ووصف العقار',
        'content': 'يقر الطرف الأول بتأجير العقار الكائن في عنوان العقار المحدد وهو عبارة عن شقة سكنية بمساحة إجمالية تبلغ 100 متر مربع.',
      },
      {
        'title': 'البند الثالث: قيمة الإيجار وطريقة السداد',
        'content': 'يلتزم الطرف الثاني بدفع مبلغ إيجار شهري قدره 5000 ج.م، ويتم السداد في موعد أقصاه 5 من كل شهر.',
      },
      {
        'title': 'البند الرابع: مدة العقد والانتهاء',
        'content': 'مدة هذا العقد سنة واحدة تبدأ من تاريخ توقيع العقد وتنتهي بمرور السنة، ويتجدد تلقائياً ما لم يخطر أحد الطرفين الآخر برغبته في عدم التجديد قبل 30 يوماً.',
      },
      {
        'title': 'البند الخامس: التأمين والصيانة',
        'content': 'يلتزم الطرف الثاني بدفع تأمين يُرد له عند انتهاء العقد بعد التأكد من سلامة العقار، ويتحمل المؤجر الصيانة الهيكلية بينما يتحمل المستأجر الصيانة الاستهلاكية.',
      },
    ];
  }

  List<Map<String, String>> _buildServicesClausesDefault() {
    return [
      {
        'title': 'البند الأول: أطراف العقد',
        'content': 'تم الاتفاق بين كل من: الطرف الأول (مقدم الخدمة) ويحمل هوية رقم 123456، والطرف الثاني (العميل) ويحمل هوية رقم 789012.',
      },
      {
        'title': 'البند الثاني: وصف الخدمات ونطاق العمل',
        'content': 'يلتزم الطرف الأول بتقديم الخدمات الاستشارية وتطوير البرمجيات للطرف الثاني حسب متطلبات العمل والمشروع المتفق عليها.',
      },
      {
        'title': 'البند الثالث: قيمة الخدمة وطريقة الدفع',
        'content': 'يلتزم الطرف الثاني بدفع مبلغ مالي إجمالي قدره 10000 ج.م، ويتم السداد كتحويل بنكي عند تسليم مراحل المشروع المتفق عليها.',
      },
      {
        'title': 'البند الرابع: مدة التنفيذ والبدء',
        'content': 'يبدأ هذا العقد من تاريخ التوقيع ويسري طوال فترة تنفيذ الخدمات والمحددة بـ 3 أشهر من تاريخ البدء.',
      },
    ];
  }

  void _editClause(int index) {
    final titleController = TextEditingController(text: _clauses[index]['title']);
    final contentController = TextEditingController(text: _clauses[index]['content']);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
            title: Text(
              'تعديل البند المتقدم',
              style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'عنوان البند'),
                  ),
                  vGap(12),
                  TextField(
                    controller: contentController,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: 'محتوى البند'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('إلغاء', style: AppTextStyles.labelMedium(isDark ? AppColors.slate400 : AppColors.slate600)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandPurple, foregroundColor: AppColors.white),
                onPressed: () {
                  setState(() {
                    _clauses[index] = {
                      'title': titleController.text,
                      'content': contentController.text,
                    };
                  });
                  Navigator.pop(context);
                },
                child: const Text('تعديل وحفظ'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openLibrary() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مكتبة البنود القانونية الإضافية',
                  style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
                ),
                vGap(12),
                Expanded(
                  child: ListView.builder(
                    itemCount: _optionalClauses.length,
                    itemBuilder: (context, index) {
                      final item = _optionalClauses[index];
                      return Card(
                        color: isDark ? AppColors.slate900 : AppColors.slate50,
                        margin: EdgeInsets.only(bottom: 10.h),
                        child: ListTile(
                          title: Text(item['title']!, style: AppTextStyles.labelMedium(AppColors.brandPurple)),
                          subtitle: Text(item['content']!, style: AppTextStyles.bodySmall(isDark ? AppColors.slate300 : AppColors.slate700)),
                          trailing: IconButton(
                            icon: const Icon(Icons.add_circle, color: AppColors.success),
                            onPressed: () {
                              setState(() {
                                _clauses.add(Map<String, String>.from(item));
                              });
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم إضافة البند للعقد بنجاح', textAlign: TextAlign.right),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openSignatureDialog(bool isPartyOne) {
    showDialog<SignatureResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return SignatureDialog(
          title: isPartyOne ? 'توقيع الطرف الأول' : 'توقيع الطرف الثاني',
          initialName: isPartyOne ? _partyOneName : _partyTwoName,
        );
      },
    ).then((result) {
      if (result != null) {
        setState(() {
          if (isPartyOne) {
            _partyOneSignature = result.signatureBytes;
            _partyOneName = result.signerName;
            _partyOneDate = result.signDate;
          } else {
            _partyTwoSignature = result.signatureBytes;
            _partyTwoName = result.signerName;
            _partyTwoDate = result.signDate;
          }
        });
      }
    });
  }

  void _clearSignature(bool isPartyOne) {
    setState(() {
      if (isPartyOne) {
        _partyOneSignature = null;
        _partyOneName = null;
        _partyOneDate = null;
      } else {
        _partyTwoSignature = null;
        _partyTwoName = null;
        _partyTwoDate = null;
      }
    });
  }

  void _generatePdf() {
    final String country = _selectedCountry == 'EG' ? 'مصر' : 'المملكة العربية السعودية';
    final state = WizardState(
      selectedCountry: _selectedCountry,
      selectedContractType: _selectedType,
      referenceCode: 'AC-${_selectedCountry.toUpperCase()}-2026-${10000 + _clauses.length * 123}',
      formData: {
        'contract_title': _selectedType == 'services' ? 'عقد تقديم خدمات استشارية' : 'عقد إيجار شقة سكنية',
        'country_name': country,
      },
      partyOneSignature: _partyOneSignature,
      partyOneName: _partyOneName,
      partyOneDate: _partyOneDate,
      partyTwoSignature: _partyTwoSignature,
      partyTwoName: _partyTwoName,
      partyTwoDate: _partyTwoDate,
      customClauses: _clauses,
      disclaimerAccepted: _disclaimerAccepted,
    );

    context.push('/pdf-preview', extra: state);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
        appBar: AppBar(
          title: Text(
            'الوضع الاحترافي المتقدم',
            style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              // 1. Selector Header
              Container(
                padding: EdgeInsets.all(16.r),
                color: isDark ? AppColors.slate800 : AppColors.white,
                child: Row(
                  children: [
                    // Country Dropdown
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCountry,
                        decoration: InputDecoration(
                          labelText: 'الدولة القانونية',
                          contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'EG', child: Text('جمهورية مصر العربية')),
                          DropdownMenuItem(value: 'SA', child: Text('المملكة العربية السعودية')),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedCountry = val ?? 'EG';
                          });
                        },
                      ),
                    ),
                    hGap(10),
                    // Type Dropdown
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedType,
                        decoration: InputDecoration(
                          labelText: 'نوع العقد',
                          contentPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'rent', child: Text('عقد إيجار سكني')),
                          DropdownMenuItem(value: 'services', child: Text('عقد خدمات عام')),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedType = val ?? 'rent';
                            _loadDefaultClauses();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Reorderable list of clauses
              Expanded(
                child: ReorderableListView.builder(
                  padding: EdgeInsets.all(16.r),
                  itemCount: _clauses.length,
                  itemBuilder: (context, index) {
                    final item = _clauses[index];
                    return Card(
                      key: ValueKey('clause_$index'),
                      color: isDark ? AppColors.slate800 : AppColors.white,
                      margin: EdgeInsets.only(bottom: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                        side: BorderSide(color: isDark ? AppColors.slate700 : AppColors.slate200),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                        leading: Container(
                          padding: EdgeInsets.all(6.r),
                          decoration: const BoxDecoration(
                            color: AppColors.brandPurple,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: AppTextStyles.labelSmall(AppColors.white).copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          item['title'] ?? 'بند بدون عنوان',
                          style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 6.h),
                          child: Text(
                            item['content'] ?? '',
                            style: AppTextStyles.bodySmall(isDark ? AppColors.slate300 : AppColors.slate700).copyWith(height: 1.4),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppColors.brandPurple),
                              onPressed: () => _editClause(index),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.error),
                              onPressed: () {
                                setState(() {
                                  _clauses.removeAt(index);
                                });
                              },
                            ),
                            const Icon(Icons.drag_handle, color: AppColors.slate400),
                          ],
                        ),
                      ),
                    );
                  },
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) {
                        newIndex -= 1;
                      }
                      final item = _clauses.removeAt(oldIndex);
                      _clauses.insert(newIndex, item);
                    });
                  },
                ),
              ),

              // 3. Add Optional Clause card
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.brandPurple),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    onPressed: _openLibrary,
                    icon: const Icon(Icons.add, color: AppColors.brandPurple),
                    label: Text(
                      'إضافة بند جديد من مكتبة البنود',
                      style: AppTextStyles.bodyMedium(AppColors.brandPurple).copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              vGap(12),

              // 4. Integrated Signatures Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildSignatureBox(
                        isDark: isDark,
                        title: _selectedType == 'services' ? 'توقيع مقدم الخدمة' : 'توقيع المؤجر',
                        signerName: _partyOneName,
                        signDate: _partyOneDate,
                        signatureBytes: _partyOneSignature,
                        onSign: () => _openSignatureDialog(true),
                        onClear: () => _clearSignature(true),
                      ),
                    ),
                    hGap(10),
                    Expanded(
                      child: _buildSignatureBox(
                        isDark: isDark,
                        title: _selectedType == 'services' ? 'توقيع العميل' : 'توقيع المستأجر',
                        signerName: _partyTwoName,
                        signDate: _partyTwoDate,
                        signatureBytes: _partyTwoSignature,
                        onSign: () => _openSignatureDialog(false),
                        onClear: () => _clearSignature(false),
                      ),
                    ),
                  ],
                ),
              ),
              vGap(12),

              // 5. Disclaimer & Action Bottom Sheet
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.slate800 : AppColors.white,
                  border: Border(top: BorderSide(color: isDark ? AppColors.slate700 : AppColors.slate200)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _disclaimerAccepted,
                          activeColor: AppColors.brandPurple,
                          onChanged: (val) {
                            setState(() {
                              _disclaimerAccepted = val ?? false;
                            });
                          },
                        ),
                        Text(
                          'أوافق على إخلاء المسؤولية القانونية للعقد',
                          style: AppTextStyles.labelSmall(isDark ? AppColors.white : AppColors.slate900).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    vGap(10),
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPurple,
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor: AppColors.brandPurple.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _disclaimerAccepted ? _generatePdf : null,
                        icon: const Icon(Icons.picture_as_pdf),
                        label: Text(
                          'إتمام ومعاينة العقد PDF',
                          style: AppTextStyles.titleSmall(AppColors.white).copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignatureBox({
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
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slate800 : AppColors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: hasSigned ? AppColors.brandPurple : (isDark ? AppColors.slate700 : AppColors.slate200),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate700).copyWith(fontWeight: FontWeight.bold),
          ),
          vGap(6),
          if (hasSigned) ...[
            Container(
              height: 48.h,
              width: double.infinity,
              color: isDark ? AppColors.slate900 : AppColors.slate50,
              padding: EdgeInsets.all(2.r),
              child: Image.memory(
                signatureBytes,
                fit: BoxFit.contain,
                color: isDark ? AppColors.white : AppColors.pureBlack,
              ),
            ),
            vGap(4),
            Text(
              signerName ?? '',
              style: AppTextStyles.labelSmall(isDark ? AppColors.white : AppColors.slate800).copyWith(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, size: 14.r, color: AppColors.brandPurple),
                  onPressed: onSign,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                hGap(8),
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 14.r, color: AppColors.error),
                  onPressed: onClear,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ] else ...[
            GestureDetector(
              onTap: onSign,
              child: Container(
                height: 70.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.slate900 : AppColors.slate50,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: DottedBorder(
                  options: RoundedRectDottedBorderOptions(
                    radius: Radius.circular(6.r),
                    color: isDark ? AppColors.slate600 : AppColors.slate300,
                    strokeWidth: 1.0,
                    dashPattern: const [4, 4],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.draw, size: 18.r, color: AppColors.slate400),
                        Text('وقّع الآن', style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate500)),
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
}
