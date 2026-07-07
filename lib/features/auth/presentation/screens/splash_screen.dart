import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;
    final authState = ref.read(authProvider);
    if (authState.isLoggedIn) {
      context.go('/shell/home');
    } else {
      context.go('/auth/phone');
    }
    // ignore: use_build_context_synchronously
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _AgainLogo(size: 64),
                const SizedBox(height: 16),
                Text(
                  'اربح مع كل عملية شراء',
                  style: GoogleFonts.tajawal(
                    fontSize: 16,
                    color: AppColors.white.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AgainLogo extends StatelessWidget {
  final double size;
  final Color? color;

  const _AgainLogo({this.size = 40, this.color});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'a',
            style: GoogleFonts.fredoka(
              fontSize: size,
              color: color ?? AppColors.white,
            ),
          ),
          TextSpan(
            text: 'G',
            style: GoogleFonts.fredoka(
              fontSize: size,
              color: AppColors.lime,
            ),
          ),
          TextSpan(
            text: 'ain',
            style: GoogleFonts.fredoka(
              fontSize: size,
              color: color ?? AppColors.white,
            ),
          ),
          WidgetSpan(
            child: Transform.translate(
              offset: Offset(0, -size * 0.3),
              child: Text(
                '●',
                style: GoogleFonts.fredoka(
                  fontSize: size * 0.3,
                  color: AppColors.pink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Export the logo widget for use in other screens
class AgainLogo extends StatelessWidget {
  final double size;
  final Color? color;

  const AgainLogo({super.key, this.size = 40, this.color});

  @override
  Widget build(BuildContext context) {
    return _AgainLogo(size: size, color: color);
  }
}
