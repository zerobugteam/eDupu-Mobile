import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'logo_sekolah.dart';

class AppHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool centered;
  final bool compact;

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.centered = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = compact ? 52.0 : 66.0;
    return Column(
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        LogoSekolah(
          size: logoSize,
          radius: compact ? 14 : 18,
        ),
        SizedBox(height: compact ? 10 : 14),
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: compact ? 16 : 19,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: AppColors.muted,
            fontSize: compact ? 11.5 : 12.5,
          ),
        ),
      ],
    );
  }
}
