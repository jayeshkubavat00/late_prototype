import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:inter_city_mob/core/constants/app_strings.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double? height;
  final double width;
  final double? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry padding;
  final bool isLoading;
  final bool isOutlined;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.height,
    this.width = double.infinity,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.textStyle,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.isLoading = false,
    this.isOutlined = false, // NEW
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height ?? 45.h,
      width: width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: isOutlined ? 0 : 2,
          backgroundColor: isOutlined
              ? Colors.transparent
              : (backgroundColor ?? AppColors.primary),
          foregroundColor: isOutlined
              ? (borderColor ?? AppColors.primary)
              : AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 50.r),
            side: isOutlined
                ? BorderSide(
                    color: borderColor ?? AppColors.primary, width: 1.5)
                : BorderSide.none,
          ),
          padding: padding,
        ),
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 22.h,
                    width: 22.w,
                    child: CircularProgressIndicator(
                      color: isOutlined
                          ? (borderColor ?? AppColors.primary)
                          : AppColors.background,
                      strokeWidth: 2,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    AppStrings.pleaseWait,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                      color: isOutlined
                          ? (borderColor ?? AppColors.primary)
                          : AppColors.background,
                    ),
                  )
                ],
              )
            : Text(
                text,
                style: textStyle ??
                    TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w500,
                      color: isOutlined
                          ? (borderColor ?? AppColors.primary)
                          : AppColors.background,
                    ),
              ),
      ),
    );
  }
}
