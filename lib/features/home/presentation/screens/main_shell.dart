import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../stores/presentation/screens/stores_screen.dart';
import 'home_screen.dart';
import '../../../tickets/presentation/screens/tickets_screen.dart';

// Provider عام للـ tab الحالي — يسمح لأي widget بتغيير التبويب
final shellTabProvider = StateProvider<int>((ref) => 1);

class MainShell extends ConsumerStatefulWidget {
  /// التبويب المبدئي: 0=المتاجر، 1=الرئيسية، 2=التذاكر
  final int initialTab;

  const MainShell({super.key, this.initialTab = 1});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  @override
  void initState() {
    super.initState();
    // ضبط التبويب المبدئي عند أول بناء
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(shellTabProvider.notifier).state = widget.initialTab;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(shellTabProvider);

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: const [
          StoresScreen(),
          HomeScreen(),
          TicketsScreen(),
        ],
      ),
      bottomNavigationBar: _AgainBottomNav(
        currentIndex: currentIndex,
        onTap: (i) => ref.read(shellTabProvider.notifier).state = i,
      ),
    );
  }
}

class _AgainBottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _AgainBottomNav({required this.currentIndex, required this.onTap});

  @override
  State<_AgainBottomNav> createState() => _AgainBottomNavState();
}

class _AgainBottomNavState extends State<_AgainBottomNav>
    with TickerProviderStateMixin {
  final List<AnimationController> _controllers = [];
  final List<Animation<double>> _scales = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 3; i++) {
      final c = AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      );
      _controllers.add(c);
      _scales.add(TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 30),
        TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.15), weight: 40),
        TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 30),
      ]).animate(c));
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _handleTap(int index) {
    _controllers[index].forward(from: 0.0);
    widget.onTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (AppStrings.stores, Icons.store_outlined, Icons.store),
      (AppStrings.home, Icons.home_outlined, Icons.home),
      (AppStrings.myTickets, Icons.confirmation_number_outlined, Icons.confirmation_number),
    ];

    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: AppColors.navy,
        border: Border(
          top: BorderSide(color: Color(0x20CCDB1E), width: 1),
        ),
      ),
      child: Row(
        children: List.generate(items.length, (i) {
          final selected = widget.currentIndex == i;
          final item = items[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => _handleTap(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedBuilder(
                animation: _scales[i],
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scales[i].value,
                    child: child,
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 3,
                      width: selected ? 24 : 0,
                      margin: const EdgeInsets.only(bottom: 4),
                      decoration: BoxDecoration(
                        color: AppColors.lime,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Icon(
                      selected ? item.$3 : item.$2,
                      color: selected ? AppColors.lime : const Color(0x66FFFFFF),
                      size: 24,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.$1,
                      style: GoogleFonts.tajawal(
                        fontSize: 11,
                        color: selected ? AppColors.lime : const Color(0x66FFFFFF),
                        fontWeight: selected ? FontWeight.w900 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
