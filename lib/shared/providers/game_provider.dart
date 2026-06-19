import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/game_model.dart';
import '../../shared/models/store_model.dart';
import '../../core/services/mock_data_service.dart';

class GameState {
  final List<GameModel> games;
  final bool isLoading;
  final String? error;

  GameState({
    this.games = const [],
    this.isLoading = false,
    this.error,
  });

  GameState copyWith({
    List<GameModel>? games,
    bool? isLoading,
    String? error,
  }) {
    return GameState(
      games: games ?? this.games,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class GameNotifier extends StateNotifier<GameState> {
  GameNotifier() : super(GameState()) {
    _init();
  }

  void _init() {
    state = state.copyWith(games: MockDataService.games);
  }

  GameModel? getGameById(String id) {
    try {
      return state.games.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }

  void updateCrowdRaceParticipants(String gameId, int count) {
    final updated = state.games.map((g) {
      if (g.id == gameId) {
        return GameModel(
          id: g.id,
          nameAr: g.nameAr,
          descriptionAr: g.descriptionAr,
          mode: g.mode,
          ticketCost: g.ticketCost,
          emoji: g.emoji,
          gradientColors: g.gradientColors,
          isTimeLimited: g.isTimeLimited,
          windowStart: g.windowStart,
          windowEnd: g.windowEnd,
          isLive: g.isLive,
          currentParticipants: count,
          maxParticipants: g.maxParticipants,
          topPlayer: g.topPlayer,
          prizePoolValue: g.prizePoolValue,
        );
      }
      return g;
    }).toList();
    state = state.copyWith(games: updated);
  }
}

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier();
});

final storesProvider = FutureProvider<List<StoreModel>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 300));
  return MockDataService.stores;
});

final selectedGameProvider = Provider.family<GameModel?, String>((ref, gameId) {
  final gameState = ref.watch(gameProvider);
  try {
    return gameState.games.firstWhere((g) => g.id == gameId);
  } catch (_) {
    return null;
  }
});
