import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppBrandLogo extends StatelessWidget {
  final double size;
  final double borderRadius;

  const AppBrandLogo({
    super.key,
    this.size = 36,
    this.borderRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryRust,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          Icons.restaurant_rounded,
          color: Colors.white,
          size: size * 0.56,
        ),
      ),
    );
  }
}
