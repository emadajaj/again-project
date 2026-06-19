import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/ticket_model.dart';
import '../../core/services/mock_data_service.dart';

class TicketState {
  final int balance;
  final List<TicketTransaction> transactions;
  final bool isLoading;
  final String? error;

  TicketState({
    this.balance = 0,
    this.transactions = const [],
    this.isLoading = false,
    this.error,
  });

  TicketState copyWith({
    int? balance,
    List<TicketTransaction>? transactions,
    bool? isLoading,
    String? error,
  }) {
    return TicketState(
      balance: balance ?? this.balance,
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TicketNotifier extends StateNotifier<TicketState> {
  TicketNotifier() : super(TicketState()) {
    _init();
  }

  void _init() {
    final user = MockDataService.currentUser;
    final transactions = MockDataService.transactions;
    state = state.copyWith(
      balance: user.ticketBalance,
      transactions: transactions,
    );
  }

  void addTickets(int count, String storeName, String storeId, String category) {
    final newBalance = state.balance + count;
    final newTransaction = TicketTransaction(
      id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
      storeId: storeId,
      storeName: storeName,
      storeCategory: category,
      ticketsChange: count,
      timestamp: DateTime.now(),
      type: 'earned',
    );
    state = state.copyWith(
      balance: newBalance,
      transactions: [newTransaction, ...state.transactions],
    );
  }

  bool spendTickets(int count, String gameName) {
    if (state.balance < count) return false;
    final newBalance = state.balance - count;
    final newTransaction = TicketTransaction(
      id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
      storeId: gameName,
      storeName: gameName,
      storeCategory: 'game',
      ticketsChange: -count,
      timestamp: DateTime.now(),
      type: 'spent',
    );
    state = state.copyWith(
      balance: newBalance,
      transactions: [newTransaction, ...state.transactions],
    );
    return true;
  }

  void addBonusTickets(int count, String source) {
    final newBalance = state.balance + count;
    final newTransaction = TicketTransaction(
      id: 'TX-${DateTime.now().millisecondsSinceEpoch}',
      storeId: source,
      storeName: source,
      storeCategory: 'bonus',
      ticketsChange: count,
      timestamp: DateTime.now(),
      type: 'bonus',
    );
    state = state.copyWith(
      balance: newBalance,
      transactions: [newTransaction, ...state.transactions],
    );
  }
}

final ticketProvider = StateNotifierProvider<TicketNotifier, TicketState>((ref) {
  return TicketNotifier();
});

final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return MockDataService.leaderboard;
});
