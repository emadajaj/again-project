import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/providers/ticket_provider.dart';
import '../../../../shared/providers/game_provider.dart';
import '../widgets/leaderboard_podium.dart';
import '../widgets/my_rank_banner.dart';
import '../widgets/game_card_list.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final ticketState = ref.watch(ticketProvider);
    final gameState = ref.watch(gameProvider);
    final leaderboardAsync = ref.watch(leaderboardProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: RefreshIndicator(
        color: AppColors.lime,
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 800));
        },
        child: CustomScrollView(
          slivers: [
            // ─── SliverAppBar with Podium ───────────────────────────────
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              floating: false,
              backgroundColor: AppColors.navy,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.navy, AppColors.navy3],
                    ),
                  ),
                  child: SafeArea(
                    child: leaderboardAsync.when(
                      data: (entries) =>
                          LeaderboardPodium(entries: entries.take(3).toList()),
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: AppColors.lime),
                      ),
                      error: (_, __) => const Center(
                        child: Text(AppStrings.errorOccurred,
                            style: TextStyle(color: AppColors.white)),
                      ),
                    ),
                  ),
                ),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.home,
                    style: GoogleFonts.fredoka(
                      fontSize: 20,
                      color: AppColors.white,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                          '${ticketState.balance}',
                          style: GoogleFonts.tajawal(
                            fontSize: 13,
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

            // ─── My Rank Banner ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: leaderboardAsync.when(
                  data: (entries) {
                    final user = authState.user;
                    if (user == null) return const SizedBox.shrink();
                    return MyRankBanner(
                      rank: user.rank,
                      name: user.fullName,
                      tickets: ticketState.balance,
                      allEntries: entries,
                    );
                  },
                  loading: () => const ShimmerCard(height: 80),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
            ),

            // ─── Games Section Header ────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.availableGames,
                      style: GoogleFonts.fredoka(
                        fontSize: 20,
                        color: AppColors.navy,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🎟️', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          Text(
                            '${AppStrings.yourBalance}${ticketState.balance}',
                            style: GoogleFonts.tajawal(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.lime,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Games Grid ──────────────────────────────────────────────
            if (gameState.isLoading)
              const SliverToBoxAdapter(child: ShimmerList(count: 4))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => GameCardWidget(
                      game: gameState.games[index],
                    ),
                    childCount: gameState.games.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
