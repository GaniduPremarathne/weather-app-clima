import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SharpCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Gradient? gradient;

  const SharpCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? AppColors.cardDark,
        gradient: gradient,
        borderRadius: BorderRadius.zero,
      ),
      child: child,
    );
  }
}
