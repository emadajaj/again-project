import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/models/game_model.dart';

class TopPlayerBanner extends StatelessWidget {
  final TopPlayer player;
  const TopPlayerBanner({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.white.withValues(alpha: 0.1), width: 1),
      ),
      child: Row(
        children: [
          const Text('🏆', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.bestPlayer,
                  style: GoogleFonts.tajawal(
                    fontSize: 11,
                    color: AppColors.textGrey,
                  ),
                ),
                Text(
                  player.playerName,
                  style: GoogleFonts.tajawal(
                    fontSize: 14,
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${AppStrings.highestPrize}${player.prize}',
                  style: GoogleFonts.tajawal(
                    fontSize: 11,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${player.score}',
            style: GoogleFonts.fredoka(
              fontSize: 22,
              color: AppColors.lime,
            ),
          ),
        ],
      ),
    );
  }
}
