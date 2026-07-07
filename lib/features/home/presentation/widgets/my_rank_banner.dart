import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/models/ticket_model.dart';

class MyRankBanner extends StatelessWidget {
  final int rank;
  final String name;
  final int tickets;
  final List<LeaderboardEntry> allEntries;

  const MyRankBanner({
    super.key,
    required this.rank,
    required this.name,
    required this.tickets,
    required this.allEntries,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showFullLeaderboard(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.navy2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x30CCDB1E), width: 1),
          boxShadow: const [AppColors.cardShadow],
        ),
        child: Row(
          children: [
            // Rank
            Text(
              '#$rank',
              style: GoogleFonts.fredoka(
                fontSize: 28,
                color: AppColors.lime,
              ),
            ),
            const SizedBox(width: 14),
            // Name + label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.currentRank,
                    style: GoogleFonts.tajawal(
                      fontSize: 11,
                      color: AppColors.textGrey,
                    ),
                  ),
                  Text(
                    name,
                    style: GoogleFonts.tajawal(
                      fontSize: 14,
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            // Ticket badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                    '$tickets تذكرة',
                    style: GoogleFonts.tajawal(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullLeaderboard(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _LeaderboardBottomSheet(entries: allEntries),
    );
  }
}

class _LeaderboardBottomSheet extends StatefulWidget {
  final List<LeaderboardEntry> entries;
  const _LeaderboardBottomSheet({required this.entries});

  @override
  State<_LeaderboardBottomSheet> createState() => _LeaderboardBottomSheetState();
}

class _LeaderboardBottomSheetState extends State<_LeaderboardBottomSheet> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [AppStrings.thisWeek, AppStrings.thisMonth, AppStrings.allTime];

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.cream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textGrey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  AppStrings.leaderboard,
                  style: GoogleFonts.fredoka(fontSize: 20, color: AppColors.navy),
                ),
              ),
              // Tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: List.generate(tabs.length, (i) {
                    final selected = _tabIndex == i;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _tabIndex = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          margin: EdgeInsets.only(left: i > 0 ? 8 : 0),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.navy : AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            tabs[i],
                            style: GoogleFonts.tajawal(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: selected ? AppColors.lime : AppColors.navy,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),
              // List
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: widget.entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final e = widget.entries[i];
                    final isMe = e.userId == 'USR-001';
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isMe ? AppColors.lime.withValues(alpha: 0.12) : AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: isMe
                            ? Border.all(color: AppColors.lime, width: 1.5)
                            : null,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: e.rank <= 3 ? AppColors.lime : AppColors.navy.withValues(alpha: 0.08),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${e.rank}',
                                style: GoogleFonts.fredoka(
                                  fontSize: 13,
                                  color: e.rank <= 3 ? AppColors.navy : AppColors.navy,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: AppColors.navy,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                e.avatarLetter,
                                style: GoogleFonts.fredoka(
                                  fontSize: 16,
                                  color: AppColors.lime,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.displayName,
                                  style: GoogleFonts.tajawal(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.navy,
                                  ),
                                ),
                                Text(
                                  e.city,
                                  style: GoogleFonts.tajawal(
                                    fontSize: 11,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '🎟️ ${e.ticketCount}',
                            style: GoogleFonts.tajawal(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: AppColors.lime,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
