import 'package:flutter/material.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';

class CommonLoader extends StatelessWidget {
  final double size;
  final Color? color;

  const CommonLoader({super.key, this.size = 30.0, this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          strokeCap: StrokeCap.butt,
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? AppColors.primary,
          ),
        ),
      ),
    );
  }
}
