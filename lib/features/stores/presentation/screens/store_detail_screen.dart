import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/models/store_model.dart';
import '../../../../shared/providers/game_provider.dart';

class StoreDetailScreen extends ConsumerWidget {
  final String storeId;
  const StoreDetailScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storesAsync = ref.watch(storesProvider);

    return storesAsync.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(child: CircularProgressIndicator(color: AppColors.lime)),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(backgroundColor: AppColors.navy),
        body: const Center(child: Text(AppStrings.errorOccurred)),
      ),
      data: (stores) {
        final store = stores.firstWhere(
          (s) => s.id == storeId,
          orElse: () => stores.first,
        );
        return _StoreDetailView(store: store);
      },
    );
  }
}

class _StoreDetailView extends StatelessWidget {
  final StoreModel store;
  const _StoreDetailView({required this.store});

  Color get _categoryColor {
    switch (store.category) {
      case 'grocery': return const Color(0xFF16a34a);
      case 'bakery': return const Color(0xFFd97706);
      case 'butcher': return const Color(0xFFdc2626);
      case 'dairy': return const Color(0xFF2563eb);
      case 'electronics': return const Color(0xFF7c3aed);
      default: return AppColors.navy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: [
          // ── Hero Header ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.navy,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [_categoryColor, AppColors.navy],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.4), width: 2),
                        ),
                        child: Center(
                          child: Text(
                            store.initials,
                            style: GoogleFonts.fredoka(
                                fontSize: 40, color: AppColors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        store.name,
                        style: GoogleFonts.fredoka(
                            fontSize: 22, color: AppColors.white),
                      ),
                      Text(
                        '${store.categoryLabel} · ${store.neighborhood}',
                        style: GoogleFonts.tajawal(
                            fontSize: 13,
                            color: AppColors.white.withValues(alpha: 0.75)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Row
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        _StatBox(
                          value: '${store.totalTicketsIssued}',
                          label: 'تذاكر صدرت',
                          icon: '🎟️',
                        ),
                        _VertDivider(),
                        _StatBox(
                          value: '${store.activePlayers}',
                          label: 'لاعب نشط',
                          icon: '👥',
                        ),
                        _VertDivider(),
                        _StatBox(
                          value: '${store.ticketsPer1000SYP}',
                          label: 'تذكرة/١٠٠٠',
                          icon: '💰',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // How to earn section
                  Text(
                    'كيفية الكسب',
                    style: GoogleFonts.fredoka(
                        fontSize: 18, color: AppColors.navy),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [AppColors.lightShadow],
                    ),
                    child: Column(
                      children: [
                        _EarnStep(
                          number: '١',
                          text: 'قم بالتسوق في ${store.name}',
                          icon: Icons.shopping_bag_outlined,
                          color: AppColors.navy,
                        ),
                        const Divider(height: 20, color: Color(0x20131936)),
                        const _EarnStep(
                          number: '٢',
                          text: 'اعرض رمز QR الخاص بك للكاشير',
                          icon: Icons.qr_code,
                          color: AppColors.lime,
                        ),
                        const Divider(height: 20, color: Color(0x20131936)),
                        const _EarnStep(
                          number: '٣',
                          text: 'يقوم التاجر بمسح الرمز',
                          icon: Icons.camera_alt_outlined,
                          color: AppColors.pink,
                        ),
                        const Divider(height: 20, color: Color(0x20131936)),
                        _EarnStep(
                          number: '٤',
                          text:
                              'تُضاف ${store.ticketsPer1000SYP} تذاكر لكل ١٠٠٠ ل.س فوراً!',
                          icon: Icons.confirmation_number_outlined,
                          color: const Color(0xFF16a34a),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Map Placeholder
                  Container(
                    height: 160,
                    decoration: BoxDecoration(
                      color: AppColors.navy.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0x20131936)),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.location_on,
                              size: 48, color: AppColors.textGrey),
                          const SizedBox(height: 8),
                          Text(
                            '${store.neighborhood} · ${store.city}',
                            style: GoogleFonts.tajawal(
                                color: AppColors.textGrey, fontSize: 14),
                          ),
                          Text(
                            store.distanceLabel,
                            style: GoogleFonts.tajawal(
                              color: AppColors.lime,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      // Floating QR button
      floatingActionButton: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 32),
        child: FloatingActionButton.extended(
          onPressed: () {},
          backgroundColor: AppColors.lime,
          label: Row(
            children: [
              const Icon(Icons.qr_code, color: AppColors.navy),
              const SizedBox(width: 8),
              Text(
                AppStrings.showQrCode,
                style: GoogleFonts.tajawal(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final String icon;
  const _StatBox({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(value,
              style: GoogleFonts.fredoka(
                  fontSize: 20, color: AppColors.lime)),
          Text(label,
              style: GoogleFonts.tajawal(
                  fontSize: 11, color: AppColors.white.withValues(alpha: 0.7))),
        ],
      ),
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 50,
      color: AppColors.white.withValues(alpha: 0.15),
    );
  }
}

class _EarnStep extends StatelessWidget {
  final String number;
  final String text;
  final IconData icon;
  final Color color;
  const _EarnStep(
      {required this.number,
      required this.text,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(icon, color: color, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.navy),
          ),
        ),
        Text(
          number,
          style: GoogleFonts.fredoka(fontSize: 18, color: color),
        ),
      ],
    );
  }
}
