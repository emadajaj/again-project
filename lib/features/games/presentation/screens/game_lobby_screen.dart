import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/models/game_model.dart';
import '../../../../shared/providers/ticket_provider.dart';
import '../../../../shared/providers/game_provider.dart';
import '../widgets/top_player_banner.dart';
import 'jumping_chicken_screen.dart';
import 'ascending_square_screen.dart';
import 'monster_gauntlet_screen.dart';
import 'scratch_card_screen.dart';
import 'morning_wheel_screen.dart';
import 'crowd_race_screen.dart';

class GameScreenShell extends ConsumerWidget {
  final String gameId;

  const GameScreenShell({super.key, required this.gameId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(selectedGameProvider(gameId));
    final ticketState = ref.watch(ticketProvider);

    if (game == null) {
      return Scaffold(
        backgroundColor: AppColors.navy,
        body: Center(
          child: Text('اللعبة غير موجودة',
              style: GoogleFonts.tajawal(color: AppColors.white)),
        ),
      );
    }

    final gradColors = game.gradientColors.map((c) => Color(c)).toList();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradColors.length >= 2
                ? gradColors
                : [AppColors.navy, AppColors.navy3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(context, game, ticketState.balance),
              Expanded(child: _buildGameContent(game)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, GameModel game, int balance) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  color: AppColors.white, size: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              game.nameAr,
              style: GoogleFonts.fredoka(
                fontSize: 20,
                color: AppColors.white,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'رصيدك: $balance 🎟️',
                style: GoogleFonts.tajawal(
                  fontSize: 12,
                  color: AppColors.white.withValues(alpha: 0.8),
                ),
              ),
              Text(
                game.isFree ? 'مجاني' : 'تكلفة: ${game.ticketCost} تذاكر',
                style: GoogleFonts.tajawal(
                  fontSize: 12,
                  color: game.isFree ? AppColors.lime : AppColors.pink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGameContent(GameModel game) {
    switch (game.id) {
      case 'G-001':
        return JumpingChickenScreenWrapper(game: game);
      case 'G-002':
        return ScratchCardScreen(game: game);
      case 'G-003':
        return MorningWheelScreen(game: game);
      case 'G-004':
        return CrowdRaceScreen(game: game);
      case 'G-005':
        return AscendingSquareScreenWrapper(game: game);
      case 'G-006':
        return MonsterGauntletScreenWrapper(game: game);
      default:
        return _GenericGameScreen(game: game);
    }
  }
}

class _GenericGameScreen extends StatelessWidget {
  final GameModel game;
  const _GenericGameScreen({required this.game});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(game.emoji, style: const TextStyle(fontSize: 80)),
                const SizedBox(height: 20),
                Text(
                  game.nameAr,
                  style: GoogleFonts.fredoka(
                    fontSize: 28,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    game.descriptionAr,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.tajawal(
                      fontSize: 15,
                      color: AppColors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('العب الآن'),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: TopPlayerBanner(player: game.topPlayer),
        ),
      ],
    );
  }
}
