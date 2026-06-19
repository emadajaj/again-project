import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/again_button.dart';
import '../../../../shared/providers/auth_provider.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  final String phone;

  const OtpVerifyScreen({super.key, required this.phone});

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  int _resendSeconds = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() {
        _resendSeconds--;
        if (_resendSeconds <= 0) _canResend = true;
      });
      return _resendSeconds > 0;
    });
  }

  void _resend() {
    if (!_canResend) return;
    setState(() {
      _resendSeconds = 60;
      _canResend = false;
      _error = null;
    });
    _startCountdown();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إعادة إرسال رمز التحقق')),
    );
  }

  Future<void> _verify(String otp) async {
    if (otp.length != 6) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final success = await ref.read(authProvider.notifier).verifyOtp(widget.phone, otp);
    if (!mounted) return;
    if (success) {
      context.go('/shell/home');
    } else {
      setState(() {
        _isLoading = false;
        _error = AppStrings.otpError;
        _otpController.clear();
      });
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultTheme = PinTheme(
      width: 52,
      height: 56,
      textStyle: GoogleFonts.tajawal(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.navy,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.navy.withValues(alpha: 0.3)),
      ),
    );

    final focusedTheme = defaultTheme.copyWith(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lime, width: 2),
      ),
    );

    final submittedTheme = defaultTheme.copyWith(
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(12),
      ),
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.navy, AppColors.navy2],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
                    alignment: Alignment.centerRight,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppStrings.enterOtp,
                    style: GoogleFonts.fredoka(
                      fontSize: 28,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${AppStrings.otpSentTo}${widget.phone}',
                    style: GoogleFonts.tajawal(
                      fontSize: 14,
                      color: AppColors.white.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Pinput(
                      controller: _otpController,
                      length: 6,
                      defaultPinTheme: defaultTheme,
                      focusedPinTheme: focusedTheme,
                      submittedPinTheme: submittedTheme,
                      errorPinTheme: defaultTheme.copyWith(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.pink, width: 2),
                        ),
                      ),
                      onCompleted: _verify,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      separatorBuilder: (index) => const SizedBox(width: 8),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: GoogleFonts.tajawal(
                        color: AppColors.pink,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  AgainButton(
                    text: 'تأكيد',
                    isLoading: _isLoading,
                    onPressed: () => _verify(_otpController.text),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: _canResend ? _resend : null,
                    child: Text(
                      _canResend
                          ? AppStrings.resendOtp
                          : '${AppStrings.resendOtp} (${_resendSeconds}ث)',
                      style: GoogleFonts.tajawal(
                        fontSize: 14,
                        color: _canResend
                            ? AppColors.lime
                            : AppColors.white.withValues(alpha: 0.4),
                        fontWeight:
                            _canResend ? FontWeight.w700 : FontWeight.w400,
                        decoration:
                            _canResend ? TextDecoration.underline : null,
                        decorationColor: AppColors.lime,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
