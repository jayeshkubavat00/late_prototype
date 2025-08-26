import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';

Widget appTextFormField({
  String? hint,
  required TextEditingController controller,
  TextInputType keyboardType = TextInputType.text,
  TextInputAction textInputAction = TextInputAction.next,
  String? Function(String?)? validator,
  void Function(PointerDownEvent)? onTapOutside,
  bool obscureText = false,
  Widget? prefixIcon,
  bool readOnly = false,
  Widget? suffixIcon,
  void Function(String)? onChanged,
  void Function()? onTap,
  void Function(String)? onFieldSubmitted,
}) {
  return TextFormField(
    readOnly: readOnly,
    onTap: onTap,
    onChanged: onChanged,
    onTapOutside: (event) => FocusManager.instance.primaryFocus!.unfocus(),
    controller: controller,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    obscureText: obscureText,
    validator: validator,
    onFieldSubmitted: onFieldSubmitted,
    style: AppTextStyles.blackSize16Medium,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.blackSize16Regular
          .copyWith(color: Colors.grey.withValues(alpha: 0.80)),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      border: commonBorder(),
      errorBorder: commonBorder(),
      disabledBorder: commonBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primary, width: 1.w),
        borderRadius: BorderRadius.circular(12.r),
      ),
      focusedErrorBorder: commonBorder(),
      enabledBorder: commonBorder(),
    ),
  );
}

InputBorder commonBorder() {
  return OutlineInputBorder(
    borderSide: BorderSide(color: AppColors.lightGrey, width: 1.w),
    borderRadius: BorderRadius.circular(12.r),
  );
}
