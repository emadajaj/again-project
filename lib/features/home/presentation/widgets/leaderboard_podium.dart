import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/models/ticket_model.dart';

class LeaderboardPodium extends StatefulWidget {
  final List<LeaderboardEntry> entries;
  const LeaderboardPodium({super.key, required this.entries});

  @override
  State<LeaderboardPodium> createState() => _LeaderboardPodiumState();
}

class _LeaderboardPodiumState extends State<LeaderboardPodium>
    with TickerProviderStateMixin {
  final List<AnimationController> _controllers = [];
  final List<Animation<Offset>> _slides = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 3; i++) {
      final c = AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      );
      _controllers.add(c);
      _slides.add(Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: c, curve: Curves.easeOutCubic)));
    }
    _animateIn();
  }

  void _animateIn() async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    _controllers[0].forward();
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    _controllers[1].forward();
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    _controllers[2].forward();
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.entries.length < 3) return const SizedBox.shrink();

    // order: 2nd (left), 1st (center), 3rd (right)
    final ordered = [widget.entries[1], widget.entries[0], widget.entries[2]];
    final heights = [60.0, 80.0, 50.0];
    final avatarSizes = [44.0, 52.0, 44.0];
    final rankColors = [AppColors.pink, AppColors.lime, AppColors.navy2];
    final podiumColors = [AppColors.pink, AppColors.lime, AppColors.navy2];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 1, 16, 8),
      child: Column(
        children: [
          Text(
            'لوحة المتصدرين',
            style: GoogleFonts.fredoka(fontSize: 18, color: AppColors.white),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(3, (i) {
              final entry = ordered[i];
              final isFirst = i == 1;
              return Expanded(
                child: SlideTransition(
                  position: _slides[i],
                  child: Column(
                    children: [
                      if (isFirst)
                        Text('👑',
                            style: TextStyle(fontSize: avatarSizes[i] * 0.55)),
                      if (!isFirst) const SizedBox(height: 24),
                      Container(
                        width: avatarSizes[i],
                        height: avatarSizes[i],
                        decoration: BoxDecoration(
                          color: rankColors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.3),
                              width: 2),
                        ),
                        child: Center(
                          child: Text(
                            entry.avatarLetter,
                            style: GoogleFonts.fredoka(
                              fontSize: avatarSizes[i] * 0.42,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: rankColors[i],
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.5),
                              width: 1),
                        ),
                        child: Center(
                          child: Text(
                            '${entry.rank}',
                            style: GoogleFonts.fredoka(
                              fontSize: 12,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.displayName,
                        style: GoogleFonts.tajawal(
                          fontSize: 11,
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        '🎟️ ${entry.ticketCount}',
                        style: GoogleFonts.tajawal(
                          fontSize: 11,
                          color: AppColors.lime,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        height: heights[i],
                        decoration: BoxDecoration(
                          color: podiumColors[i],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
