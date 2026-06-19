import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class TicketBadge extends StatelessWidget {
  final int count;
  final double fontSize;
  final EdgeInsets padding;

  const TicketBadge({
    super.key,
    required this.count,
    this.fontSize = 13,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎟️', style: TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            '$count تذكرة',
            style: GoogleFonts.tajawal(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class EarnRateBadge extends StatelessWidget {
  final int rate;

  const EarnRateBadge({super.key, required this.rate});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            color: AppColors.lime,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$rate',
              style: GoogleFonts.fredoka(
                fontSize: 22,
                color: AppColors.navy,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'تذكرة/١٠٠٠',
          style: GoogleFonts.tajawal(
            fontSize: 10,
            color: AppColors.navy,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
