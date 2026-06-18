import 'dart:typed_data';
import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/core/widgets/signature_pad.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' hide TextDirection;

class SignatureDialog extends StatefulWidget {
  final String? initialName;
  final String title;

  const SignatureDialog({
    super.key,
    this.initialName,
    required this.title,
  });

  @override
  State<SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<SignatureDialog> {
  final GlobalKey<SignaturePadState> _padKey = GlobalKey<SignaturePadState>();
  final TextEditingController _nameController = TextEditingController();
  final String _dateString = DateFormat('yyyy/MM/dd').format(DateTime.now());
  bool _hasDrawn = false;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _nameController.addListener(_validate);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _validate() {
    setState(() {
      _isValid = _nameController.text.trim().isNotEmpty && _hasDrawn;
    });
  }

  void _onDraw() {
    if (!_hasDrawn) {
      setState(() {
        _hasDrawn = true;
        _validate();
      });
    }
  }

  void _clearPad() {
    _padKey.currentState?.clear();
    setState(() {
      _hasDrawn = false;
      _validate();
    });
  }

  Future<void> _saveSignature() async {
    final bytes = await _padKey.currentState?.exportPngBytes();
    if (bytes != null && mounted) {
      Navigator.of(context).pop(SignatureResult(
        signatureBytes: bytes,
        signerName: _nameController.text.trim(),
        signDate: _dateString,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.title,
                      style: AppTextStyles.titleMedium(isDark ? AppColors.white : AppColors.slate900),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: isDark ? AppColors.slate400 : AppColors.slate600),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                vGap(12),
                
                // Name Input
                Text(
                  'اسم الموقع بالكامل',
                  style: AppTextStyles.labelMedium(isDark ? AppColors.slate300 : AppColors.slate700),
                ),
                vGap(6),
                TextField(
                  controller: _nameController,
                  style: TextStyle(
                    color: isDark ? AppColors.white : AppColors.slate900,
                    fontSize: 14.sp,
                  ),
                  decoration: InputDecoration(
                    hintText: 'مثال: محمد أحمد عبدالله',
                    hintStyle: AppTextStyles.bodySmall(isDark ? AppColors.slate500 : AppColors.slate400),
                    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                    filled: true,
                    fillColor: isDark ? AppColors.slate900 : AppColors.slate50,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.slate700 : AppColors.slate200,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(
                        color: AppColors.brandPurple,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                vGap(16),

                // Signature Pad
                Text(
                  'ارسم توقيعك في المربع أدناه',
                  style: AppTextStyles.labelMedium(isDark ? AppColors.slate300 : AppColors.slate700),
                ),
                vGap(6),
                Container(
                  height: 180.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.slate900 : AppColors.white,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: DottedBorder(
                    options: RoundedRectDottedBorderOptions(
                      radius: Radius.circular(12.r),
                      color: _hasDrawn ? AppColors.brandPurple : (isDark ? AppColors.slate700 : AppColors.slate300),
                      strokeWidth: 1.5,
                      dashPattern: const [6, 4],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(2.r),
                      child: SignaturePad(
                        key: _padKey,
                        onDraw: _onDraw,
                        strokeColor: isDark ? AppColors.white : AppColors.slate900,
                        backgroundColor: isDark ? AppColors.slate900 : AppColors.slate50,
                        strokeWidth: 3.5,
                      ),
                    ),
                  ),
                ),
                vGap(10),

                // Date Label
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'تاريخ التوقيع:',
                      style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
                    ),
                    Text(
                      _dateString,
                      style: AppTextStyles.labelSmall(isDark ? AppColors.white : AppColors.slate900).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                vGap(20),

                // Buttons
                Row(
                  children: [
                    // Save Button
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandPurple,
                            foregroundColor: AppColors.white,
                            disabledBackgroundColor: AppColors.brandPurple.withValues(alpha: 0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _isValid ? _saveSignature : null,
                          child: Text(
                            'حفظ التوقيع',
                            style: AppTextStyles.titleSmall(AppColors.white).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    hGap(8),
                    // Clear Button
                    SizedBox(
                      height: 48.h,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: isDark ? AppColors.slate700 : AppColors.slate200),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        onPressed: _clearPad,
                        child: Text(
                          'مسح',
                          style: AppTextStyles.bodyMedium(isDark ? AppColors.slate300 : AppColors.slate700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SignatureResult {
  final Uint8List signatureBytes;
  final String signerName;
  final String signDate;

  SignatureResult({
    required this.signatureBytes,
    required this.signerName,
    required this.signDate,
  });
}
