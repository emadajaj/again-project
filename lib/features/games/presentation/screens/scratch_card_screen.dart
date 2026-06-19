import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/models/game_model.dart';
import '../../../../shared/providers/ticket_provider.dart';

class ScratchCardScreen extends ConsumerStatefulWidget {
  final GameModel game;
  const ScratchCardScreen({super.key, required this.game});

  @override
  ConsumerState<ScratchCardScreen> createState() => _ScratchCardScreenState();
}

class _ScratchCardScreenState extends ConsumerState<ScratchCardScreen> {
  bool _gameStarted = false;
  bool _revealed = false;
  double _scratchProgress = 0.0;
  final List<Offset> _scratchedPoints = [];
  String _prize = '';
  Color _prizeColor = AppColors.lime;
  bool _riskOffered = false;
  bool _riskTaken = false;

  final _prizes = [
    ('٥,٠٠٠ ل.س 🎉', AppColors.lime),
    ('١٠,٠٠٠ ل.س 🎊', const Color(0xFF2563eb)),
    ('٢٠,٠٠٠ ل.س ⭐', const Color(0xFFca8a04)),
    ('٣٠,٠٠٠ ل.س 🏆', AppColors.pink),
    ('حاول مرة أخرى 😅', AppColors.textGrey),
    ('حاول مرة أخرى 😅', AppColors.textGrey),
  ];

  void _startGame() {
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
    final idx = DateTime.now().millisecond % _prizes.length;
    setState(() {
      _gameStarted = true;
      _prize = _prizes[idx].$1;
      _prizeColor = _prizes[idx].$2;
      _scratchedPoints.clear();
      _scratchProgress = 0;
      _revealed = false;
      _riskOffered = false;
      _riskTaken = false;
    });
    HapticFeedback.mediumImpact();
  }

  void _onScratch(Offset position) {
    if (_revealed) return;
    setState(() {
      _scratchedPoints.add(position);
      _scratchProgress = (_scratchedPoints.length / 60).clamp(0.0, 1.0);
    });
    if (_scratchProgress >= 0.7 && !_revealed) {
      _revealCard();
    }
  }

  void _revealCard() {
    setState(() => _revealed = true);
    HapticFeedback.heavyImpact();
    if (!_prize.contains('حاول')) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        setState(() => _riskOffered = true);
      });
    }
  }

  void _takeRisk() {
    if (!ref.read(ticketProvider.notifier)
        .spendTickets(1, 'سحب الحظ - مخاطرة')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('رصيدك غير كافٍ للمخاطرة!',
              style: GoogleFonts.tajawal(color: AppColors.white)),
          backgroundColor: AppColors.pink,
        ),
      );
      return;
    }
    HapticFeedback.heavyImpact();
    final isDouble = DateTime.now().millisecond % 2 == 0;
    setState(() {
      _riskTaken = true;
      _riskOffered = false;
      if (isDouble) {
        _prize = 'ضاعفنا جائزتك! 🎉🎉';
        _prizeColor = AppColors.lime;
        ref.read(ticketProvider.notifier).addBonusTickets(3, 'سحب الحظ - مضاعفة');
      } else {
        _prize = 'ضاعت الجائزة! 💔';
        _prizeColor = AppColors.pink;
      }
    });
  }

  void _resetGame() {
    setState(() {
      _gameStarted = false;
      _revealed = false;
      _scratchProgress = 0;
      _scratchedPoints.clear();
      _prize = '';
      _riskOffered = false;
      _riskTaken = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!_gameStarted) ...[
            const Text('🎴', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            Text(
              'احكك البطاقة واكتشف جائزتك!',
              style: GoogleFonts.tajawal(
                fontSize: 18,
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lime,
                  foregroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'ابدأ (${widget.game.ticketCost} 🎟️)',
                  style: GoogleFonts.tajawal(
                      fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ] else ...[
            // Scratch Card Area
            GestureDetector(
              onPanUpdate: (details) {
                final box = context.findRenderObject() as RenderBox?;
                if (box == null) return;
                final localPos = box.globalToLocal(details.globalPosition);
                _onScratch(localPos);
              },
              child: Container(
                width: 300,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    // Prize layer (underneath)
                    Container(
                      decoration: BoxDecoration(
                        color: _prizeColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          _prize,
                          style: GoogleFonts.fredoka(
                            fontSize: 22,
                            color: AppColors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    // Scratch overlay
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: _revealed ? 0.0 : 1.0 - _scratchProgress,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFa8a8a8), Color(0xFFd0d0d0), Color(0xFFb0b0b0)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.touch_app,
                                  size: 40, color: AppColors.white),
                              const SizedBox(height: 8),
                              Text(
                                'احكك هنا!',
                                style: GoogleFonts.tajawal(
                                  fontSize: 18,
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Progress
            if (!_revealed)
              Column(
                children: [
                  Text(
                    'احكك أكثر... ${(_scratchProgress * 100).toInt()}%',
                    style: GoogleFonts.tajawal(
                        fontSize: 13,
                        color: AppColors.white.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _scratchProgress,
                      backgroundColor: AppColors.white.withValues(alpha: 0.2),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppColors.lime),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            if (_revealed && !_riskOffered && !_riskTaken) ...[
              const SizedBox(height: 16),
              Text(
                '🎉 لقد فزت بـ: $_prize',
                style: GoogleFonts.fredoka(
                    fontSize: 18, color: AppColors.lime),
                textAlign: TextAlign.center,
              ),
            ],
            if (_riskOffered) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      '🎲 خاطر بتذكرة إضافية؟',
                      style: GoogleFonts.tajawal(
                        fontSize: 15,
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ضاعف جائزتك أو خسرها!',
                      style: GoogleFonts.tajawal(
                          fontSize: 12,
                          color: AppColors.white.withValues(alpha: 0.7)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _takeRisk,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.pink,
                                foregroundColor: AppColors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: Text('خاطر! 🎲',
                                  style: GoogleFonts.tajawal(
                                      fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton(
                              onPressed: _resetGame,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: AppColors.lime, width: 1.5),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              child: Text('استلم الجائزة',
                                  style: GoogleFonts.tajawal(
                                    color: AppColors.lime,
                                    fontWeight: FontWeight.w900,
                                  )),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (_riskTaken || (_revealed && !_riskOffered)) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _resetGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.navy,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('العب مجدداً',
                      style: GoogleFonts.tajawal(
                          fontSize: 15, fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
