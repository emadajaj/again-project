import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/phone_entry_screen.dart';
import '../features/auth/presentation/screens/otp_verify_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/home/presentation/screens/main_shell.dart';
import '../features/stores/presentation/screens/stores_screen.dart';
import '../features/stores/presentation/screens/store_detail_screen.dart';
import '../features/tickets/presentation/screens/tickets_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/games/presentation/screens/game_lobby_screen.dart';


final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SplashScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      GoRoute(
        path: '/auth/phone',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const PhoneEntryScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      GoRoute(
        path: '/auth/otp/:phone',
        pageBuilder: (context, state) {
          final phone = state.pathParameters['phone'] ?? '';
          return CustomTransitionPage(
            key: state.pageKey,
            child: OtpVerifyScreen(phone: phone),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 300),
          );
        },
      ),
      GoRoute(
        path: '/auth/register',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const RegisterScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => const MainShell(),
        routes: [
          GoRoute(
            path: '/shell/stores',
            builder: (_, __) => const StoresScreen(),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return MaterialPage(child: StoreDetailScreen(storeId: id));
                },
              ),
            ],
          ),
          GoRoute(
            path: '/shell/home',
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: '/shell/tickets',
            builder: (_, __) => const TicketsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/games/:gameId',
        pageBuilder: (context, state) {
          final gameId = state.pathParameters['gameId'] ?? '';
          return CustomTransitionPage(
            key: state.pageKey,
            child: GameScreenShell(gameId: gameId),
            transitionsBuilder: (_, anim, __, child) => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: child,
            ),
            transitionDuration: const Duration(milliseconds: 250),
          );
        },
      ),
    ],
  );
});
