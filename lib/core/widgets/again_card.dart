import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AgainCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? borderRadius;
  final Color? color;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadows;
  final Border? border;

  const AgainCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.color,
    this.onTap,
    this.shadows,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color ?? AppColors.white,
          borderRadius: BorderRadius.circular(borderRadius ?? 18),
          boxShadow: shadows ?? [AppColors.lightShadow],
          border: border,
        ),
        child: child,
      ),
    );
  }
}
