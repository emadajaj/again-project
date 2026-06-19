import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/models/game_model.dart';
import '../../../../shared/providers/ticket_provider.dart';

class CrowdRaceScreen extends ConsumerStatefulWidget {
  final GameModel game;
  const CrowdRaceScreen({super.key, required this.game});

  @override
  ConsumerState<CrowdRaceScreen> createState() => _CrowdRaceScreenState();
}

class _CrowdRaceScreenState extends ConsumerState<CrowdRaceScreen>
    with TickerProviderStateMixin {
  bool _joined = false;
  int _participants = 67;
  int _secondsLeft = 6322; // ~1h 45m 22s
  Timer? _timer;
  Timer? _participantTimer;
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _participants = widget.game.currentParticipants;

    _pulseCtrl = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.0).animate(_pulseCtrl);

    // Countdown timer
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) _secondsLeft--;
      });
    });

    // Simulate live participant joins
    _participantTimer =
        Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      if (_participants < widget.game.maxParticipants) {
        setState(() => _participants++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _participantTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  String get _timeString {
    final h = _secondsLeft ~/ 3600;
    final m = (_secondsLeft % 3600) ~/ 60;
    final s = _secondsLeft % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _joinRace() {
    if (!ref.read(ticketProvider.notifier)
        .spendTickets(widget.game.ticketCost, widget.game.nameAr)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('رصيدك غير كافٍ!',
              style: GoogleFonts.tajawal(color: AppColors.white)),
          backgroundColor: AppColors.pink,
        ),
      );
      return;
    }
    HapticFeedback.heavyImpact();
    setState(() {
      _joined = true;
      _participants++;
    });
  }

  bool get _isAlmostFull =>
      _participants >= (widget.game.maxParticipants * 0.9).toInt();

  @override
  Widget build(BuildContext context) {
    final progressVal = _participants / widget.game.maxParticipants;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      decoration: _isAlmostFull
          ? null
          : null,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          children: [
            // Prize Pool
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: AppColors.lime.withValues(alpha: 0.3), width: 1),
              ),
              child: Column(
                children: [
                  Text(
                    'الجائزة الحالية',
                    style: GoogleFonts.tajawal(
                        fontSize: 13,
                        color: AppColors.white.withValues(alpha: 0.7)),
                  ),
                  Text(
                    '${AppStrings.currentPrize}${_formatMoney(widget.game.prizePoolValue)} ل.س',
                    style: GoogleFonts.fredoka(
                        fontSize: 26, color: AppColors.lime),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Participant Circle Progress
            AnimatedBuilder(
              animation: _isAlmostFull ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
              builder: (_, child) => Transform.scale(
                scale: _isAlmostFull ? _pulseAnim.value : 1.0,
                child: child,
              ),
              child: Container(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: CircularProgressIndicator(
                        value: progressVal,
                        strokeWidth: 10,
                        backgroundColor: AppColors.white.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _isAlmostFull ? AppColors.pink : AppColors.lime,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$_participants',
                          style: GoogleFonts.fredoka(
                              fontSize: 34, color: AppColors.white),
                        ),
                        Text(
                          '/ ${widget.game.maxParticipants}',
                          style: GoogleFonts.tajawal(
                            fontSize: 14,
                            color: AppColors.white.withValues(alpha: 0.6),
                          ),
                        ),
                        Text(
                          'مشارك',
                          style: GoogleFonts.tajawal(
                            fontSize: 12,
                            color: AppColors.lime,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Almost full warning
            if (_isAlmostFull) ...[
              const SizedBox(height: 8),
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, child) => Opacity(
                  opacity: _pulseAnim.value,
                  child: child,
                ),
                child: Text(
                  '${AppStrings.spotsLeft}${widget.game.maxParticipants - _participants}${AppStrings.spotsLeftSuffix}',
                  style: GoogleFonts.tajawal(
                    fontSize: 18,
                    color: AppColors.pink,
                    fontWeight: FontWeight.w900,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],

            const SizedBox(height: 14),

            // Timer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.timer, color: AppColors.pink, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '${AppStrings.endsIn}$_timeString',
                    style: GoogleFonts.tajawal(
                      fontSize: 15,
                      color: AppColors.pink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Avatars row
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: (_participants).clamp(0, 20),
                itemBuilder: (_, i) {
                  final letters = ['ر', 'خ', 'س', 'م', 'ف', 'أ', 'ن', 'ع', 'ي', 'ل'];
                  final colors = [
                    AppColors.lime, AppColors.pink, AppColors.navy2,
                    const Color(0xFF2563eb), const Color(0xFF16a34a),
                  ];
                  return Container(
                    width: 36,
                    height: 36,
                    margin: const EdgeInsets.only(left: 4),
                    decoration: BoxDecoration(
                      color: colors[i % colors.length],
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Center(
                      child: Text(
                        letters[i % letters.length],
                        style: GoogleFonts.fredoka(
                            fontSize: 14, color: AppColors.white),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Join Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _joined ? null : _joinRace,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _joined
                      ? const Color(0xFF16a34a)
                      : AppColors.lime,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  disabledBackgroundColor: const Color(0xFF16a34a),
                  disabledForegroundColor: AppColors.white,
                ),
                child: Text(
                  _joined
                      ? AppStrings.inRace
                      : '${AppStrings.joinRace}',
                  style: GoogleFonts.tajawal(
                      fontSize: 16, fontWeight: FontWeight.w900,
                      color: _joined ? AppColors.white : AppColors.navy),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMoney(int value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)},٠٠٠';
    }
    return '$value';
  }
}
