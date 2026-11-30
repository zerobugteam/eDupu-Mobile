import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Menampilkan logo resmi SMKS Puger berformat PNG transparan dengan ikon cadangan.
class LogoSekolah extends StatelessWidget {
  final double size;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final List<BoxShadow>? boxShadow;

  const LogoSekolah({
    super.key,
    this.size = 64,
    this.radius = 16,
    this.padding = EdgeInsets.zero,
    this.backgroundColor = Colors.transparent,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: boxShadow,
      ),
      child: Image.asset(
        'assets/images/logo_smk_puger.png',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(
          Icons.school_rounded,
          size: size * 0.65,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
