import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../features/wizard/presentation/cubit/wizard_state.dart';

class PdfGeneratorService {
  const PdfGeneratorService._();

  static Future<Uint8List> generateContractPdf(WizardState state) async {
    final pdf = pw.Document();

    // Load Cairo Font from assets
    final fontData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
    final cairoFont = pw.Font.ttf(fontData);

    final isServices = state.selectedContractType == 'services';
    final String contractTitle = state.formData['contract_title'] ??
        (isServices ? 'عقد تقديم خدمات استشارية' : 'عقد إيجار شقة سكنية');
    final String country = state.formData['country_name'] ??
        (state.selectedCountry == 'EG' ? 'مصر' : state.selectedCountry);

    // Prepare clauses
    final List<Map<String, String>> clauses = state.customClauses != null && state.customClauses!.isNotEmpty
        ? state.customClauses!
        : (isServices
            ? _buildServicesClausesData(state)
            : _buildRentClausesData(state));

    // Decode signature images if available
    pw.MemoryImage? signature1;
    if (state.partyOneSignature != null) {
      signature1 = pw.MemoryImage(state.partyOneSignature!);
    }

    pw.MemoryImage? signature2;
    if (state.partyTwoSignature != null) {
      signature2 = pw.MemoryImage(state.partyTwoSignature!);
    }

    // Build PDF document
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: cairoFont),
        build: (context) {
          return [
            // Header Logo & Branding
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'عقود عربية',
                      style: pw.TextStyle(
                        font: cairoFont,
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFF7C3AED),
                      ),
                      textDirection: pw.TextDirection.rtl,
                    ),
                    pw.Text(
                      'Arab Contracts',
                      style: pw.TextStyle(
                        font: cairoFont,
                        fontSize: 10,
                        color: PdfColor.fromInt(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'رقم العقد: ${state.referenceCode}',
                      style: pw.TextStyle(font: cairoFont, fontSize: 11, color: PdfColor.fromInt(0xFF334155)),
                      textDirection: pw.TextDirection.rtl,
                    ),
                    pw.Text(
                      'التاريخ: ${DateTime.now().toString().substring(0, 16)}',
                      style: pw.TextStyle(font: cairoFont, fontSize: 10, color: PdfColor.fromInt(0xFF64748B)),
                      textDirection: pw.TextDirection.rtl,
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Divider(color: PdfColor.fromInt(0xFFCBD5E1), thickness: 1),
            pw.SizedBox(height: 15),

            // Contract Title
            pw.Center(
              child: pw.Text(
                contractTitle,
                style: pw.TextStyle(
                  font: cairoFont,
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromInt(0xFF0F172A),
                ),
                textDirection: pw.TextDirection.rtl,
              ),
            ),
            pw.SizedBox(height: 20),

            // Meta Info Table
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromInt(0xFFF8FAFC),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: PdfColor.fromInt(0xFFE2E8F0)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildMetaCell('نوع العقد', isServices ? 'عقد تقديم خدمات' : 'عقد إيجار سكني', cairoFont),
                  _buildMetaCell('الدولة', country, cairoFont),
                  _buildMetaCell('المرجع', state.referenceCode, cairoFont),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Clauses Rendering
            ...clauses.map((clause) {
              return pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 15),
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFFFFFFFF),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  border: pw.Border.all(color: PdfColor.fromInt(0xFFE2E8F0)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      clause['title']!,
                      style: pw.TextStyle(
                        font: cairoFont,
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFF7C3AED),
                      ),
                      textDirection: pw.TextDirection.rtl,
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      clause['content']!,
                      style: pw.TextStyle(
                        font: cairoFont,
                        fontSize: 10,
                        color: PdfColor.fromInt(0xFF334155),
                        lineSpacing: 4.5,
                      ),
                      textDirection: pw.TextDirection.rtl,
                    ),
                  ],
                ),
              );
            }),

            pw.SizedBox(height: 25),
            pw.Divider(color: PdfColor.fromInt(0xFFE2E8F0)),
            pw.SizedBox(height: 20),

            // Signatures Section Title
            pw.Text(
              'توقيع الأطراف:',
              style: pw.TextStyle(
                font: cairoFont,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromInt(0xFF0F172A),
              ),
              textDirection: pw.TextDirection.rtl,
            ),
            pw.SizedBox(height: 15),

            // Side-by-Side Signatures Grid
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                // Party 1 Signature
                pw.Expanded(
                  child: pw.Container(
                    margin: const pw.EdgeInsets.only(left: 10),
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                      border: pw.Border.all(color: PdfColor.fromInt(0xFFE2E8F0)),
                      color: PdfColor.fromInt(0xFFF8FAFC),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text(
                          isServices ? 'الطرف الأول (مقدم الخدمة)' : 'الطرف الأول (المؤجر)',
                          style: pw.TextStyle(font: cairoFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                          textDirection: pw.TextDirection.rtl,
                        ),
                        pw.SizedBox(height: 8),
                        if (signature1 != null)
                          pw.Container(
                            height: 60,
                            child: pw.Image(signature1),
                          )
                        else
                          pw.Container(
                            height: 60,
                            alignment: pw.Alignment.center,
                            child: pw.Text(
                              'لم يتم التوقيع',
                              style: pw.TextStyle(font: cairoFont, fontSize: 9, color: PdfColor.fromInt(0xFF94A3B8)),
                              textDirection: pw.TextDirection.rtl,
                            ),
                          ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          'الاسم: ${state.partyOneName ?? "---"}',
                          style: pw.TextStyle(font: cairoFont, fontSize: 9),
                          textDirection: pw.TextDirection.rtl,
                        ),
                        pw.Text(
                          'التاريخ: ${state.partyOneDate ?? "---"}',
                          style: pw.TextStyle(font: cairoFont, fontSize: 9, color: PdfColor.fromInt(0xFF64748B)),
                          textDirection: pw.TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                ),
                // Party 2 Signature
                pw.Expanded(
                  child: pw.Container(
                    margin: const pw.EdgeInsets.only(right: 10),
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                      border: pw.Border.all(color: PdfColor.fromInt(0xFFE2E8F0)),
                      color: PdfColor.fromInt(0xFFF8FAFC),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text(
                          isServices ? 'الطرف الثاني (العميل)' : 'الطرف الثاني (المستأجر)',
                          style: pw.TextStyle(font: cairoFont, fontSize: 10, fontWeight: pw.FontWeight.bold),
                          textDirection: pw.TextDirection.rtl,
                        ),
                        pw.SizedBox(height: 8),
                        if (signature2 != null)
                          pw.Container(
                            height: 60,
                            child: pw.Image(signature2),
                          )
                        else
                          pw.Container(
                            height: 60,
                            alignment: pw.Alignment.center,
                            child: pw.Text(
                              'بانتظار توقيع الطرف الثاني',
                              style: pw.TextStyle(font: cairoFont, fontSize: 9, color: PdfColor.fromInt(0xFFE28743)),
                              textDirection: pw.TextDirection.rtl,
                            ),
                          ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          'الاسم: ${state.partyTwoName ?? "---"}',
                          style: pw.TextStyle(font: cairoFont, fontSize: 9),
                          textDirection: pw.TextDirection.rtl,
                        ),
                        pw.Text(
                          'التاريخ: ${state.partyTwoDate ?? "---"}',
                          style: pw.TextStyle(font: cairoFont, fontSize: 9, color: PdfColor.fromInt(0xFF64748B)),
                          textDirection: pw.TextDirection.rtl,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ];
        },
        footer: (context) {
          return pw.Container(
            alignment: pw.Alignment.center,
            margin: const pw.EdgeInsets.only(top: 15),
            child: pw.Text(
              'صفحة ${context.pageNumber} من ${context.pagesCount}',
              style: pw.TextStyle(font: cairoFont, fontSize: 9, color: PdfColor.fromInt(0xFF94A3B8)),
              textDirection: pw.TextDirection.rtl,
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildMetaCell(String label, String value, pw.Font font) {
    return pw.Column(
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(font: font, fontSize: 9, color: PdfColor.fromInt(0xFF64748B)),
          textDirection: pw.TextDirection.rtl,
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(font: font, fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColor.fromInt(0xFF1E293B)),
          textDirection: pw.TextDirection.rtl,
        ),
      ],
    );
  }

  static List<Map<String, String>> _buildRentClausesData(WizardState state) {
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
      {
        'title': 'البند الأول: تحديد أطراف العقد',
        'content': 'تم الاتفاق بتاريخ $date بين كل من: الطرف الأول (المؤجر): $landlord ويحمل هوية رقم $landlordId، والطرف الثاني (المستأجر): $tenant ويحمل هوية رقم $tenantId.',
      },
      {
        'title': 'البند الثاني: موضوع العقد ووصف العقار',
        'content': 'يقر الطرف الأول بتأجير العقار الكائن في: $address وهو عبارة عن $type بمساحة إجمالية تبلغ $area متر مربع.',
      },
      {
        'title': 'البند الثالث: قيمة الإيجار وطريقة السداد',
        'content': 'يلتزم الطرف الثاني بدفع مبلغ إيجار قدره $rent $currency ($freq)، ويتم السداد في موعد أقصاه $due.',
      },
      {
        'title': 'البند الرابع: مدة العقد والانتهاء',
        'content': 'مدة هذا العقد $duration تبدأ من تاريخ $start وتنتهي في $end، ويتجدد تلقائياً ما لم يخطر أحد الطرفين الآخر برغبته في عدم التجديد قبل $notice يوماً من انتهاء العقد.',
      },
      {
        'title': 'البند الخامس: التأمين',
        'content': 'يلتزم الطرف الثاني بدفع تأمين قدره $deposit $currency يُرد له عند انتهاء العقد بعد التأكد من سلامة العقار وخلوه من أي تلفيات.',
      },
      {
        'title': 'البند السادس: التزامات المستأجر',
        'content': 'يلتزم الطرف الثاني بالمحافظة على العقار وعدم إجراء أي تعديلات دون موافقة خطية من الطرف الأول، ودفع فواتير الخدمات (كهرباء، مياه، غاز).',
      },
      {
        'title': 'البند السابع: الصيانة والإصلاحات',
        'content': 'يتحمل الطرف الأول تكاليف الصيانة الرئيسية والإصلاحات الهيكلية، بينما يتحمل الطرف الثاني الصيانة العادية والأضرار الناتجة عن سوء الاستخدام.',
      },
    ];
  }

  static List<Map<String, String>> _buildServicesClausesData(WizardState state) {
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
      {
        'title': 'البند الأول: أطراف العقد',
        'content': 'تم الاتفاق بتاريخ $date بين كل من: الطرف الأول (مقدم الخدمة): $provider ويحمل سجل تجاري/هوية رقم $providerId، والطرف الثاني (العميل): $client ويحمل هوية رقم $clientId.',
      },
      {
        'title': 'البند الثاني: وصف الخدمات ونطاق العمل',
        'content': 'يلتزم الطرف الأول بتقديم الخدمات التالية للطرف الثاني: $desc',
      },
      {
        'title': 'البند الثالث: قيمة الخدمة وطريقة الدفع',
        'content': 'يلتزم الطرف الثاني بدفع مبلغ إجمالي قدره $val $currency، ويتم السداد عن طريق ($method) في موعد أقصاه $due.',
      },
      {
        'title': 'البند الرابع: مدة التنفيذ والبدء',
        'content': 'يبدأ هذا العقد من تاريخ $start ويسري طوال فترة تنفيذ الخدمات والمحددة بـ ($duration) من تاريخ البدء.',
      },
      {
        'title': 'البند الخامس: التزامات مقدم الخدمة',
        'content': 'يلتزم مقدم الخدمة بأداء الخدمات بأعلى معايير الجودة والمهنية، والحفاظ على سرية معلومات العميل وعدم إفشائها لأي طرف ثالث.',
      },
      {
        'title': 'البند السادس: التزامات العميل',
        'content': 'يلتزم العميل بتزويد مقدم الخدمة بكافة البيانات والمعلومات اللازمة لتسهيل أداء العمل، وسداد الدفعات المالية في مواعيدها المحددة دون تأخير.',
      },
    ];
  }
}
