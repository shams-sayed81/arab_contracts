import 'dart:async';
import 'package:arab_contracts/core/helpers/spacing.dart';
import 'package:arab_contracts/core/theme/app_colors.dart';
import 'package:arab_contracts/core/theme/app_text_styles.dart';
import 'package:arab_contracts/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:arab_contracts/features/auth/presentation/widgets/auth_card_wrapper.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class IdentityVerificationView extends StatefulWidget {
  const IdentityVerificationView({super.key});

  @override
  State<IdentityVerificationView> createState() => _IdentityVerificationViewState();
}

class _IdentityVerificationViewState extends State<IdentityVerificationView> {
  // Document slots state
  String? _frontFileName;
  String? _frontFileSize;
  double _frontProgress = 0.0;
  bool _frontUploading = false;
  String? _frontError;

  String? _backFileName;
  String? _backFileSize;
  double _backProgress = 0.0;
  bool _backUploading = false;
  String? _backError;

  String? _selfieFileName;
  String? _selfieFileSize;
  double _selfieProgress = 0.0;
  bool _selfieUploading = false;
  String? _selfieError;

  void _simulateUpload(String slot, int option) {
    setState(() {
      if (slot == 'front') {
        _frontUploading = true;
        _frontProgress = 0.0;
        _frontError = null;
        _frontFileName = null;
      } else if (slot == 'back') {
        _backUploading = true;
        _backProgress = 0.0;
        _backError = null;
        _backFileName = null;
      } else {
        _selfieUploading = true;
        _selfieProgress = 0.0;
        _selfieError = null;
        _selfieFileName = null;
      }
    });

    Timer? timer;
    double progress = 0.0;

    timer = Timer.periodic(const Duration(milliseconds: 150), (t) {
      progress += 0.15;
      if (progress >= 1.0) {
        progress = 1.0;
        timer?.cancel();

        setState(() {
          if (slot == 'front') {
            _frontUploading = false;
            if (option == 1) {
              _frontFileName = 'national_id_front_cam.jpg';
              _frontFileSize = '1.8 MB';
            } else if (option == 2) {
              _frontFileName = 'national_id_front_gallery.png';
              _frontFileSize = '2.3 MB';
            } else if (option == 3) {
              _frontError = 'حجم الملف يتجاوز الحد الأقصى المسموح به (5 ميجابايت).';
            } else {
              _frontError = 'صيغة الملف غير مدعومة. يرجى اختيار ملف بصيغة PNG أو JPG.';
            }
          } else if (slot == 'back') {
            _backUploading = false;
            if (option == 1) {
              _backFileName = 'national_id_back_cam.jpg';
              _backFileSize = '1.9 MB';
            } else if (option == 2) {
              _backFileName = 'national_id_back_gallery.png';
              _backFileSize = '2.1 MB';
            } else if (option == 3) {
              _backError = 'حجم الملف يتجاوز الحد الأقصى المسموح به (5 ميجابايت).';
            } else {
              _backError = 'صيغة الملف غير مدعومة. يرجى اختيار ملف بصيغة PNG أو JPG.';
            }
          } else {
            _selfieUploading = false;
            if (option == 1) {
              _selfieFileName = 'selfie_capture.jpg';
              _selfieFileSize = '1.2 MB';
            } else if (option == 2) {
              _selfieFileName = 'selfie_gallery.png';
              _selfieFileSize = '1.7 MB';
            } else if (option == 3) {
              _selfieError = 'حجم الملف يتجاوز الحد الأقصى المسموح به (5 ميجابايت).';
            } else {
              _selfieError = 'صيغة الملف غير مدعومة. يرجى اختيار ملف بصيغة PNG أو JPG.';
            }
          }
        });
      } else {
        setState(() {
          if (slot == 'front') {
            _frontProgress = progress;
          } else if (slot == 'back') {
            _backProgress = progress;
          } else {
            _selfieProgress = progress;
          }
        });
      }
    });
  }

  void _showImagePicker(BuildContext context, String slot) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.all(20.r),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'اختر مصدر الملف 📂',
                    style: AppTextStyles.headlineSmall(
                      isDark ? AppColors.white : AppColors.slate900,
                    ),
                  ),
                  vGap(16),
                  ListTile(
                    leading: const Icon(Icons.camera_alt_outlined, color: AppColors.brandPurple),
                    title: const Text('التقاط صورة من الكاميرا'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _simulateUpload(slot, 1);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library_outlined, color: AppColors.brandPurple),
                    title: const Text('اختيار من معرض الصور'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _simulateUpload(slot, 2);
                    },
                  ),
                  const Divider(),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
                    child: Text(
                      'أدوات محاكاة الأخطاء (للتجربة والتقييم):',
                      style: AppTextStyles.bodySmall(isDark ? AppColors.slate400 : AppColors.slate500),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.error_outline, color: AppColors.error),
                    title: const Text('محاكاة: ملف يتجاوز حجم 5MB'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _simulateUpload(slot, 3);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.error),
                    title: const Text('محاكاة: ملف غير مدعوم (PDF)'),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _simulateUpload(slot, 4);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _removeFile(String slot) {
    setState(() {
      if (slot == 'front') {
        _frontFileName = null;
        _frontFileSize = null;
        _frontError = null;
      } else if (slot == 'back') {
        _backFileName = null;
        _backFileSize = null;
        _backError = null;
      } else {
        _selfieFileName = null;
        _selfieFileSize = null;
        _selfieError = null;
      }
    });
  }

  bool _isSubmitEnabled() {
    // Front ID & Back ID are mandatory, Selfie is optional/recommended
    return _frontFileName != null && _backFileName != null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is KycSubmittedState) {
          // Show verification success dialog
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) {
              final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
              final textColor = isDark ? AppColors.white : AppColors.slate900;
              final contentColor = isDark ? AppColors.slate300 : AppColors.slate700;
              return Directionality(
                textDirection: TextDirection.rtl,
                child: AlertDialog(
                  backgroundColor: isDark ? AppColors.slate800 : AppColors.white,
                  title: Text('تم إرسال المستندات! 🎉', style: AppTextStyles.titleLarge(textColor)),
                  content: Text(
                    'يجري الآن مراجعة هويتك الوطنية من قبل فريق المراجعة القانوني. يمكنك استخدام التطبيق بميزات محدودة لحين التفعيل.',
                    style: AppTextStyles.bodyMedium(contentColor),
                  ),
                  actions: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandPurple,
                        foregroundColor: AppColors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(dialogContext); // Close dialog
                        context.go('/home'); // Redirect to dashboard
                      },
                      child: Text('الدخول للوحة التحكم', style: AppTextStyles.titleMedium(AppColors.white)),
                    ),
                  ],
                ),
              );
            },
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<AuthCubit>();
        final isLoading = state is AuthLoading;

        return AuthCardWrapper(
          title: 'التحقق من الهوية (KYC) 🛡️',
          subtitle: 'تحميل المستندات الرسمية لإثبات هويتك وتفعيل الميزات القانونية للحساب',
          headerSubtitle: 'تأكيد أمان الحساب',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Banner
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: AppColors.brandPurple.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: AppColors.brandPurple.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.brandPurple),
                    hGap(10),
                    Expanded(
                      child: Text(
                        'إثبات الهوية مطلوب قانوناً للسماح لك بإنشاء، توقيع، أو إدارة العقود الرسمية.',
                        style: AppTextStyles.labelSmall(isDark ? AppColors.slate300 : AppColors.slate800).copyWith(
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              vGap(20),

              // Slot 1: Front ID Card (Mandatory)
              _buildUploadSlot(
                context: context,
                isDark: isDark,
                slot: 'front',
                title: 'صورة الهوية الوطنية (الأمام)',
                fileName: _frontFileName,
                fileSize: _frontFileSize,
                progress: _frontProgress,
                isUploading: _frontUploading,
                error: _frontError,
              ),
              vGap(16),

              // Slot 2: Back ID Card (Mandatory)
              _buildUploadSlot(
                context: context,
                isDark: isDark,
                slot: 'back',
                title: 'صورة الهوية الوطنية (الخلف)',
                fileName: _backFileName,
                fileSize: _backFileSize,
                progress: _backProgress,
                isUploading: _backUploading,
                error: _backError,
              ),
              vGap(16),

              // Slot 3: Selfie (Mandatory/Required)
              _buildUploadSlot(
                context: context,
                isDark: isDark,
                slot: 'selfie',
                title: 'صورة شخصية Selfie (مطلوبة للمطابقة)',
                fileName: _selfieFileName,
                fileSize: _selfieFileSize,
                progress: _selfieProgress,
                isUploading: _selfieUploading,
                error: _selfieError,
              ),
              vGap(30),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 54.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPurple,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: AppColors.brandPurple.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  onPressed: !_isSubmitEnabled() || isLoading
                      ? null
                      : () {
                          cubit.submitKyc(
                            idFront: _frontFileName!,
                            idBack: _backFileName!,
                            selfie: _selfieFileName,
                          );
                        },
                  child: isLoading
                      ? SizedBox(
                          height: 20.r,
                          width: 20.r,
                          child: const CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                        )
                      : Text(
                          'تأكيد وإرسال للتحقق',
                          style: AppTextStyles.titleMedium(AppColors.white),
                        ),
                ),
              ),
              vGap(16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUploadSlot({
    required BuildContext context,
    required bool isDark,
    required String slot,
    required String title,
    required String? fileName,
    required String? fileSize,
    required double progress,
    required bool isUploading,
    required String? error,
  }) {
    final primaryColor = AppColors.brandPurple;

    // 1. Uploading State
    if (isUploading) {
      final percentage = (progress * 100).toInt();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900)),
          vGap(8),
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: isDark ? AppColors.slate800 : AppColors.slate50,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: isDark ? AppColors.slate700 : AppColors.slate200),
            ),
            child: Row(
              children: [
                SizedBox(
                  height: 20.r,
                  width: 20.r,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 3,
                    color: primaryColor,
                    backgroundColor: isDark ? AppColors.slate700 : AppColors.slate200,
                  ),
                ),
                hGap(16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'جاري رفع الملف... $percentage%',
                        style: AppTextStyles.bodyMedium(isDark ? AppColors.white : AppColors.slate800),
                      ),
                      vGap(4),
                      LinearProgressIndicator(
                        value: progress,
                        color: primaryColor,
                        backgroundColor: isDark ? AppColors.slate700 : AppColors.slate200,
                        minHeight: 3.h,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // 2. File Selected Preview State
    if (fileName != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900)),
          vGap(8),
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: isDark ? AppColors.slate800 : AppColors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.success.withValues(alpha: 0.5), width: 1.5),
            ),
            child: Row(
              children: [
                // Thumb icon
                Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: const Icon(Icons.article_outlined, color: AppColors.success),
                ),
                hGap(12),
                // File info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: AppTextStyles.labelSmall(isDark ? AppColors.white : AppColors.slate900).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      vGap(2),
                      Text(
                        fileSize!,
                        style: AppTextStyles.labelSmall(isDark ? AppColors.slate400 : AppColors.slate500),
                      ),
                    ],
                  ),
                ),
                // Actions
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: primaryColor),
                  onPressed: () => _showImagePicker(context, slot),
                  icon: const Icon(Icons.autorenew, size: 16),
                  label: Text('استبدال', style: AppTextStyles.labelSmall(primaryColor).copyWith(fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  onPressed: () => _removeFile(slot),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // 3. Error / Validation Failed State
    final hasError = error != null;

    // 4. Empty / Dropzone State
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.titleSmall(isDark ? AppColors.white : AppColors.slate900)),
        vGap(8),
        InkWell(
          onTap: () => _showImagePicker(context, slot),
          borderRadius: BorderRadius.circular(12.r),
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              radius: Radius.circular(12.r),
              color: hasError
                  ? AppColors.error
                  : (isDark ? AppColors.slate700 : AppColors.slate300),
              strokeWidth: 1.5,
              dashPattern: const [6, 3],
            ),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: isDark ? AppColors.slate800 : AppColors.slate50,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    color: hasError ? AppColors.error : primaryColor,
                    size: 32.r,
                  ),
                  vGap(8),
                  Text(
                    'اضغط هنا لتحميل الملف',
                    style: AppTextStyles.labelSmall(hasError ? AppColors.error : (isDark ? AppColors.white : AppColors.slate800)).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  vGap(4),
                  Text(
                    'يدعم صيغ JPG, PNG بحد أقصى 5 ميجابايت',
                    style: AppTextStyles.labelSmall(hasError ? AppColors.error : (isDark ? AppColors.slate400 : AppColors.slate500)),
                  ),
                  if (hasError) ...[
                    vGap(8),
                    Text(
                      error,
                      style: AppTextStyles.labelSmall(AppColors.error).copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
