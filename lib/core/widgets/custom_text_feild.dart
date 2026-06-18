import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CustomTextFormField extends StatefulWidget {
  const CustomTextFormField({
    super.key,
    this.hintText,
    required this.textInputType,
    this.validator,
    this.icon,
    this.initialValue,
    this.maxLines,
    this.onChanged,
    this.minLines,
    this.controller,
    this.labelText,
    this.inputFormatters,
    this.hintWidget,
  });
  final String? labelText;
  final int? maxLines;
  final IconData? icon;
  final String? hintText;
  final int? minLines;
  final TextInputType textInputType;
  final String? Function(String?)? validator;
  final void Function(String?)? onChanged;
  final String? initialValue;
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? hintWidget;
  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  late bool _isObscured;
  late bool? showFields = false;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.textInputType == TextInputType.visiblePassword;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.slate100 : AppColors.black;
    final hintColor = isDark ? AppColors.slate400 : AppColors.slate500;
    final fillColor = isDark ? AppColors.slate800 : AppColors.lightGrey;
    final iconColor = isDark ? AppColors.slate300 : AppColors.black;

    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      obscureText: _isObscured,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      cursorColor: AppColors.secondary,
      maxLines: widget.maxLines ?? 1,
      minLines: widget.minLines ?? 1,
      keyboardType: widget.textInputType,
      textAlign: TextAlign.start,
      style: AppTextStyles.font16BlackBold.copyWith(color: textColor),

      validator: widget.validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return 'هذا الحقل مطلوب';
            }
            return null;
          },

      decoration: InputDecoration(
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.error, width: 1),
        ),
        errorStyle: AppTextStyles.font14BlackRegular.copyWith(
          color: AppColors.error,
          height: 1.2,
          overflow: TextOverflow.visible,
        ),
        errorMaxLines: 3,
        labelText: widget.labelText,
        hintText: widget.hintText,
        hint: widget.hintWidget,

        labelStyle: AppTextStyles.font16BlackBold.copyWith(
          color: iconColor,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: AppTextStyles.font16BlackRegular.copyWith(color: hintColor),
        filled: true,
        fillColor: fillColor,
        border: _buildBorder(isDark),
        enabledBorder: _buildBorder(isDark),
        focusedBorder: _buildBorder(isDark, focused: true),
        suffixIcon: _buildSuffixIcon(iconColor),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
      ),
    );
  }

  Widget? _buildSuffixIcon(Color iconColor) {
    if (widget.textInputType == TextInputType.visiblePassword) {
      return GestureDetector(
        onTap: () {
          setState(() {
            _isObscured = !_isObscured;
          });
        },
        child: Icon(
          _isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: iconColor,
        ),
      );
    } else if (widget.icon != null) {
      return Icon(widget.icon, color: iconColor);
    } else if (widget.textInputType == TextInputType.emailAddress) {
      return Icon(Icons.email_outlined, color: iconColor);
    }
    return null;
  }

  OutlineInputBorder _buildBorder(bool isDark, {bool focused = false}) {
    final borderColor = isDark ? Colors.white : AppColors.black;
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: focused
          ? BorderSide(color: borderColor, width: 2)
          : BorderSide.none,
    );
  }
}
