import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';

class ProfileTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const ProfileTile({
    super.key,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1, // minimal shadow
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      shadowColor: AppColors.lightGrey.withValues(alpha: 0.40),
      color: AppColors.background,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6),
      child: Theme(
        data: ThemeData(highlightColor: Colors.transparent),
        child: ListTile(
          splashColor: Colors.transparent,
          selectedColor: Colors.transparent,
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          trailing:
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          onTap: onTap,
        ),
      ),
    );
  }
}
