import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/user_model.dart';
import '../../core/services/mock_data_service.dart';

class AuthState {
  final bool isLoggedIn;
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({
    this.isLoggedIn = false,
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    UserModel? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  // ── تجاوز تسجيل الدخول: المستخدم مُسجَّل دخوله تلقائيًا بالبيانات التجريبية ──
  AuthNotifier()
      : super(AuthState(
          isLoggedIn: true,
          user: MockDataService.currentUser,
        ));

  Future<void> login(String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(seconds: 1));
    state = state.copyWith(
      isLoggedIn: true,
      user: MockDataService.currentUser,
      isLoading: false,
    );
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(seconds: 1));
    if (otp == '123456' || otp.length == 6) {
      state = state.copyWith(
        isLoggedIn: true,
        user: MockDataService.currentUser,
        isLoading: false,
      );
      return true;
    }
    state = state.copyWith(isLoading: false, error: 'رمز التحقق غير صحيح');
    return false;
  }

  Future<void> register({
    required String fullName,
    required String phone,
    required String neighborhood,
    required String city,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(seconds: 1));
    final newUser = MockDataService.currentUser.copyWith(
      fullName: fullName,
      phoneNumber: phone,
      neighborhood: neighborhood,
      city: city,
    );
    state = state.copyWith(
      isLoggedIn: true,
      user: newUser,
      isLoading: false,
    );
  }

  void logout() {
    state = AuthState();
  }

  void updateUser(UserModel user) {
    state = state.copyWith(user: user);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
