import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/models/game_model.dart';
import '../../../../shared/providers/ticket_provider.dart';

class MorningWheelScreen extends ConsumerStatefulWidget {
  final GameModel game;
  const MorningWheelScreen({super.key, required this.game});

  @override
  ConsumerState<MorningWheelScreen> createState() => _MorningWheelScreenState();
}

class _MorningWheelScreenState extends ConsumerState<MorningWheelScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinCtrl;
  late Animation<double> _spinAnim;
  bool _isSpinning = false;
  bool _hasSpun = false;
  double _currentAngle = 0;
  int _landedSegment = -1;

  final _segments = [
    ('لا شيء', AppColors.navy2, false),
    ('+٢ تذاكر', AppColors.lime, true),
    ('لا شيء', AppColors.navy3, false),
    ('قسيمة! ⭐', AppColors.pink, true),
    ('لا شيء', AppColors.navy2, false),
    ('+٢ تذاكر', AppColors.lime, true),
    ('لا شيء', AppColors.navy3, false),
    ('لا شيء', AppColors.navy2, false),
  ];

  bool get _isInWindow {
    final now = TimeOfDay.now();
    final start = widget.game.windowStart;
    final end = widget.game.windowEnd;
    if (start == null || end == null) return true;
    final nowMin = now.hour * 60 + now.minute;
    final startMin = start.hour * 60 + start.minute;
    final endMin = end.hour * 60 + end.minute;
    return nowMin >= startMin && nowMin <= endMin;
  }

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    super.dispose();
  }

  void _spin() {
    if (_isSpinning || _hasSpun) return;
    HapticFeedback.heavyImpact();
    final random = Random();
    final extraSpins = 4 + random.nextInt(3);
    final landSeg = random.nextInt(_segments.length);
    final segAngle = 2 * pi / _segments.length;
    final targetAngle = _currentAngle + (extraSpins * 2 * pi) + (landSeg * segAngle);

    _spinAnim = Tween<double>(begin: _currentAngle, end: targetAngle).animate(
      CurvedAnimation(parent: _spinCtrl, curve: Curves.decelerate),
    );

    setState(() {
      _isSpinning = true;
      _landedSegment = -1;
    });

    _spinCtrl.forward(from: 0).then((_) {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _isSpinning = false;
        _hasSpun = true;
        _currentAngle = targetAngle;
        _landedSegment = landSeg;
      });
      final seg = _segments[landSeg];
      if (seg.$3) {
        if (seg.$1.contains('تذاكر')) {
          ref.read(ticketProvider.notifier).addBonusTickets(2, 'الدوامة الصباحية');
        }
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          _showResultDialog(seg.$1, true);
        });
      } else {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (!mounted) return;
          _showResultDialog('لا شيء هذه المرة 😅', false);
        });
      }
    });
  }

  void _showResultDialog(String result, bool isWin) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: AppColors.navy,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isWin ? '🎉' : '😅',
              style: const TextStyle(fontSize: 60),
            ),
            const SizedBox(height: 12),
            Text(
              isWin ? 'مبروك!' : 'حظاً أوفر!',
              style: GoogleFonts.fredoka(fontSize: 26, color: AppColors.lime),
            ),
            const SizedBox(height: 8),
            Text(
              result,
              style: GoogleFonts.tajawal(fontSize: 18, color: AppColors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lime,
                  foregroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('حسناً',
                    style: GoogleFonts.tajawal(
                        fontSize: 16, fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInWindow) {
      return _LockedWheelView(game: widget.game);
    }
    if (_hasSpun) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🌅', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'عدّ غداً! 🌅',
              style: GoogleFonts.fredoka(fontSize: 26, color: AppColors.white),
            ),
            const SizedBox(height: 8),
            Text(
              'تعود الدوامة المجانية غداً الصباح',
              style: GoogleFonts.tajawal(
                  fontSize: 14, color: AppColors.white.withValues(alpha: 0.7)),
            ),
          ],
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Wheel
        Stack(
          alignment: Alignment.topCenter,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 0),
              child: _WheelArrow(),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: AnimatedBuilder(
                animation: _isSpinning ? _spinAnim : const AlwaysStoppedAnimation(0),
                builder: (_, __) {
                  final angle = _isSpinning ? _spinAnim.value : _currentAngle;
                  return Transform.rotate(
                    angle: angle,
                    child: _WheelPainterWidget(
                      segments: _segments,
                      landedSegment: _landedSegment,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          _isSpinning ? 'تدور...' : AppStrings.spin,
          style: GoogleFonts.tajawal(
              fontSize: 14,
              color: AppColors.white.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isSpinning ? null : _spin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lime,
                foregroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                disabledBackgroundColor: AppColors.lime.withValues(alpha: 0.4),
              ),
              child: Text(
                AppStrings.spin,
                style: GoogleFonts.tajawal(
                    fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WheelArrow extends StatelessWidget {
  const _WheelArrow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      width: 30,
      child: CustomPaint(painter: _ArrowPainter()),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.pink
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _WheelPainterWidget extends StatelessWidget {
  final List<(String, Color, bool)> segments;
  final int landedSegment;

  const _WheelPainterWidget(
      {required this.segments, required this.landedSegment});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(240, 240),
      painter: _WheelPainter(segments: segments, landedSegment: landedSegment),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<(String, Color, bool)> segments;
  final int landedSegment;

  _WheelPainter({required this.segments, required this.landedSegment});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segAngle = 2 * pi / segments.length;

    for (int i = 0; i < segments.length; i++) {
      final paint = Paint()
        ..color = segments[i].$2
        ..style = PaintingStyle.fill;
      final startAngle = i * segAngle - pi / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segAngle,
        true,
        paint,
      );

      // Text
      final textAngle = startAngle + segAngle / 2;
      final textRadius = radius * 0.65;
      final textCenter = Offset(
        center.dx + textRadius * cos(textAngle),
        center.dy + textRadius * sin(textAngle),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: segments[i].$1,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      tp.layout();
      canvas.save();
      canvas.translate(textCenter.dx, textCenter.dy);
      canvas.rotate(textAngle + pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // Center circle
    final centerPaint = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 28, centerPaint);
    final borderPaint = Paint()
      ..color = AppColors.lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, 28, borderPaint);
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.landedSegment != landedSegment;
}

class _LockedWheelView extends StatelessWidget {
  final GameModel game;
  const _LockedWheelView({required this.game});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔒', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'الدوامة مغلقة الآن',
            style: GoogleFonts.fredoka(fontSize: 24, color: AppColors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'متاحة من ٧:٠٠ صباحاً حتى ١٠:٠٠ صباحاً',
            style: GoogleFonts.tajawal(
              fontSize: 14,
              color: AppColors.white.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.access_time, color: AppColors.lime, size: 20),
                const SizedBox(width: 8),
                Text(
                  'عد في الصباح! 🌅',
                  style: GoogleFonts.tajawal(
                      fontSize: 15, color: AppColors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
