import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/models/game_model.dart';
import '../../../../shared/providers/ticket_provider.dart';

class RevealLadderScreen extends ConsumerStatefulWidget {
  final GameModel game;
  const RevealLadderScreen({super.key, required this.game});

  @override
  ConsumerState<RevealLadderScreen> createState() => _RevealLadderScreenState();
}

class _RevealLadderScreenState extends ConsumerState<RevealLadderScreen>
    with TickerProviderStateMixin {
  int _currentCard = -1; // -1 = not started
  bool _gameStarted = false;
  bool _gameOver = false;
  bool _won = false;
  int _bustIndex = -1;
  final List<AnimationController> _flipControllers = [];
  final List<Animation<double>> _flipAnimations = [];

  final _tiers = [
    ('بون ٥,٠٠٠ ل.س', const Color(0xFF16a34a)),
    ('قسيمة ١٥,٠٠٠ ل.س', const Color(0xFF2563eb)),
    ('قسيمة ٣٠,٠٠٠ ل.س', const Color(0xFFca8a04)),
    ('قسيمة ٦٠,٠٠٠ ل.س', const Color(0xFFea580c)),
    ('الجائزة الكبرى 🏆', AppColors.lime),
  ];

  @override
  void initState() {
    super.initState();
    _bustIndex = 1 + (DateTime.now().millisecond % 4);
    for (int i = 0; i < 5; i++) {
      final c = AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      );
      _flipControllers.add(c);
      _flipAnimations.add(
        Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(parent: c, curve: Curves.easeInOut),
        ),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _flipControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _startGame() {
    final ticketNotifier = ref.read(ticketProvider.notifier);
    if (!ticketNotifier.spendTickets(widget.game.ticketCost, widget.game.nameAr)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('رصيدك غير كافٍ!',
              style: GoogleFonts.tajawal(color: AppColors.white)),
          backgroundColor: AppColors.pink,
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _gameStarted = true;
      _currentCard = 0;
    });
  }

  void _flipCard(int index) {
    if (!_gameStarted || _gameOver) return;
    if (index != _currentCard) return;
    _flipControllers[index].forward();
    HapticFeedback.mediumImpact();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      if (index == _bustIndex) {
        HapticFeedback.heavyImpact();
        setState(() {
          _gameOver = true;
          _won = false;
        });
      } else if (index == 4) {
        HapticFeedback.heavyImpact();
        setState(() {
          _gameOver = true;
          _won = true;
        });
      } else {
        setState(() {
          _currentCard = index + 1;
        });
      }
    });
  }

  void _cashOut() {
    if (_currentCard < 1) return;
    HapticFeedback.heavyImpact();
    setState(() {
      _gameOver = true;
      _won = true;
    });
    final earnedTier = _currentCard > 0 ? _currentCard - 1 : 0;
    ref.read(ticketProvider.notifier).addBonusTickets(
        earnedTier + 1, 'سلّم الكشف - جائزة');
    _showPrizeDialog(_tiers[earnedTier].$1);
  }

  void _showPrizeDialog(String prize) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 12),
            Text(
              'مبروك!',
              style: GoogleFonts.fredoka(
                  fontSize: 28, color: AppColors.lime),
            ),
            const SizedBox(height: 8),
            Text(
              'لقد فزت بـ: $prize',
              style: GoogleFonts.tajawal(
                  fontSize: 16, color: AppColors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _resetGame();
              },
              child: const Text('العب مجدداً'),
            ),
          ],
        ),
      ),
    );
  }

  void _resetGame() {
    for (final c in _flipControllers) {
      c.reset();
    }
    setState(() {
      _gameStarted = false;
      _gameOver = false;
      _won = false;
      _currentCard = -1;
      _bustIndex = 1 + (DateTime.now().millisecond % 4);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'سلّم الكشف 🪜',
            style: GoogleFonts.fredoka(fontSize: 22, color: AppColors.white),
          ),
          const SizedBox(height: 16),
          // Cards Column (top to bottom = tier 5 to tier 1)
          Expanded(
            child: ListView.separated(
              reverse: true,
              itemCount: 5,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final isActive = _gameStarted && i == _currentCard && !_gameOver;
                final isFlipped = _flipControllers[i].isCompleted ||
                    (_flipControllers[i].value > 0.5);
                final isBust = i == _bustIndex && isFlipped;

                return AnimatedBuilder(
                  animation: _flipAnimations[i],
                  builder: (_, child) {
                    final angle = _flipAnimations[i].value * 3.14159;
                    return Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(angle > 1.5707 ? 3.14159 - angle : -angle),
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: () => _flipCard(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 72,
                          decoration: BoxDecoration(
                            color: isFlipped
                                ? (isBust ? AppColors.pink : _tiers[i].$2)
                                : (isActive ? AppColors.lime.withValues(alpha: 0.3) : AppColors.navy2),
                            borderRadius: BorderRadius.circular(12),
                            border: isActive
                                ? Border.all(color: AppColors.lime, width: 2.5)
                                : null,
                            boxShadow: isActive
                                ? [BoxShadow(
                                    color: AppColors.lime.withValues(alpha: 0.4),
                                    blurRadius: 12,
                                  )]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              isFlipped
                                  ? (isBust ? 'خسرت! 💥' : _tiers[i].$1)
                                  : (isActive ? '👆 اضغط للكشف' : '❓'),
                              style: GoogleFonts.tajawal(
                                fontSize: isFlipped ? 14 : 16,
                                fontWeight: FontWeight.w900,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Buttons
          if (!_gameStarted)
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
                  '${AppStrings.playNow} (${widget.game.ticketCost} 🎟️)',
                  style: GoogleFonts.tajawal(
                      fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          if (_gameStarted && !_gameOver && _currentCard > 0)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _cashOut,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.lime,
                        foregroundColor: AppColors.navy,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        AppStrings.cashOut,
                        style: GoogleFonts.tajawal(
                            fontSize: 14, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => _flipCard(_currentCard),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.white, width: 1.5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        AppStrings.pushOn,
                        style: GoogleFonts.tajawal(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          if (_gameOver && !_won)
            Column(
              children: [
                Text(
                  AppStrings.betterLuck,
                  style: GoogleFonts.fredoka(
                      fontSize: 22, color: AppColors.pink),
                ),
                const SizedBox(height: 12),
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
                    child: Text(
                      'العب مجدداً',
                      style: GoogleFonts.tajawal(
                          fontSize: 15, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
