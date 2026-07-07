import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/models/ticket_model.dart';
import '../../../../shared/providers/auth_provider.dart';
import '../../../../shared/providers/ticket_provider.dart';

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen>
    with TickerProviderStateMixin {
  late AnimationController _qrController;
  late Animation<double> _qrScale;
  late Animation<double> _qrOpacity;
  late AnimationController _refreshCtrl;
  late Animation<double> _refreshRotation;

  @override
  void initState() {
    super.initState();
    _qrController = AnimationController(
        duration: const Duration(milliseconds: 400), vsync: this);
    _qrScale = Tween<double>(begin: 0.85, end: 1.0)
        .animate(CurvedAnimation(parent: _qrController, curve: Curves.easeOut));
    _qrOpacity = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _qrController, curve: Curves.easeIn));
    _qrController.forward();

    _refreshCtrl = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    _refreshRotation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _refreshCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _qrController.dispose();
    _refreshCtrl.dispose();
    super.dispose();
  }

  void _refreshQr() async {
    await _refreshCtrl.forward(from: 0.0);
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final ticketState = ref.watch(ticketProvider);
    final user = authState.user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: RefreshIndicator(
        color: AppColors.lime,
        onRefresh: () async => await Future.delayed(const Duration(milliseconds: 800)),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // ── Header ───────────────────────────────────────────────
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.navy, AppColors.navy2],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 32),
                child: Column(
                  children: [
                    Text(
                      'مرحباً، ${user.fullName}!',
                      style: GoogleFonts.fredoka(
                          fontSize: 24, color: AppColors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.showQrToMerchant,
                      style: GoogleFonts.tajawal(
                        fontSize: 14,
                        color: AppColors.white.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Ticket Balance
                    Text(
                      '🎟️ ${ticketState.balance}',
                      style: GoogleFonts.fredoka(
                          fontSize: 52, color: AppColors.lime),
                    ),
                    Text(
                      AppStrings.ticketsAvailable,
                      style: GoogleFonts.tajawal(
                        fontSize: 14,
                        color: AppColors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── QR Code Card ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeTransition(
                  opacity: _qrOpacity,
                  child: ScaleTransition(
                    scale: _qrScale,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [AppColors.strongShadow],
                      ),
                      child: Column(
                        children: [
                          QrImageView(
                            data: 'AGAIN-${user.id}',
                            version: QrVersions.auto,
                            size: 220,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: AppColors.navy,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: AppColors.navy,
                            ),
                            embeddedImage: null,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${AppStrings.yourNumber}${user.phoneNumber.length >= 4 ? user.phoneNumber.substring(user.phoneNumber.length - 4) : user.phoneNumber}',
                            style: GoogleFonts.tajawal(
                              fontSize: 12,
                              color: AppColors.textGrey,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Refresh button
                          GestureDetector(
                            onTap: _refreshQr,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: AppColors.lime,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: RotationTransition(
                                  turns: _refreshRotation,
                                  child: const Icon(
                                    Icons.refresh,
                                    color: AppColors.navy,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Instructions ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [AppColors.lightShadow],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'كيف تكسب تذاكر؟',
                        style: GoogleFonts.fredoka(
                            fontSize: 16, color: AppColors.navy),
                      ),
                      const SizedBox(height: 12),
                      const _InstructionStep(
                        step: '١',
                        text: AppStrings.completePurchase,
                        icon: Icons.shopping_bag_outlined,
                        color: AppColors.navy,
                      ),
                      const SizedBox(height: 8),
                      const _InstructionStep(
                        step: '٢',
                        text: AppStrings.showCodeToMerchant,
                        icon: Icons.qr_code,
                        color: AppColors.lime,
                      ),
                      const SizedBox(height: 8),
                      const _InstructionStep(
                        step: '٣',
                        text: AppStrings.merchantScansCode,
                        icon: Icons.camera_alt_outlined,
                        color: AppColors.pink,
                      ),
                      const SizedBox(height: 8),
                      const _InstructionStep(
                        step: '٤',
                        text: AppStrings.ticketsAddedInstantly,
                        icon: Icons.confirmation_number_outlined,
                        color: Color(0xFF16a34a),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Transaction History ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.ticketHistory,
                          style: GoogleFonts.fredoka(
                              fontSize: 18, color: AppColors.navy),
                        ),
                        GestureDetector(
                          onTap: () {},
                          child: Text(
                            AppStrings.viewAll,
                            style: GoogleFonts.tajawal(
                              fontSize: 13,
                              color: AppColors.lime,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [AppColors.lightShadow],
                      ),
                      child: ticketState.transactions.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(32),
                              child: Center(
                                child: Text(
                                  'لا توجد معاملات بعد',
                                  style: GoogleFonts.tajawal(
                                      color: AppColors.textGrey),
                                ),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  ticketState.transactions.length.clamp(0, 5),
                              separatorBuilder: (_, __) => const Divider(
                                  height: 1, color: Color(0x10131936)),
                              itemBuilder: (_, i) => _TicketHistoryTile(
                                  tx: ticketState.transactions[i]),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _InstructionStep extends StatelessWidget {
  final String step;
  final String text;
  final IconData icon;
  final Color color;
  const _InstructionStep(
      {required this.step,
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
          child: Center(child: Icon(icon, color: color, size: 18)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.navy),
          ),
        ),
        Text(
          step,
          style:
              GoogleFonts.fredoka(fontSize: 18, color: AppColors.textGrey),
        ),
      ],
    );
  }
}

class _TicketHistoryTile extends StatelessWidget {
  final TicketTransaction tx;
  const _TicketHistoryTile({required this.tx});

  Color get _catColor {
    if (tx.storeCategory == 'game') return AppColors.navy3;
    if (tx.storeCategory == 'bonus') return AppColors.lime;
    switch (tx.storeCategory) {
      case 'grocery': return const Color(0xFF16a34a);
      case 'bakery': return const Color(0xFFd97706);
      case 'butcher': return const Color(0xFFdc2626);
      case 'dairy': return const Color(0xFF2563eb);
      default: return AppColors.navy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _catColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                tx.storeInitials,
                style: GoogleFonts.fredoka(
                    fontSize: 18, color: AppColors.white),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.storeName,
                  style: GoogleFonts.tajawal(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  tx.relativeTime,
                  style: GoogleFonts.tajawal(
                      fontSize: 11, color: AppColors.textGrey),
                ),
              ],
            ),
          ),
          Text(
            '${tx.isEarned ? "+" : ""}${tx.ticketsChange} 🎟️',
            style: GoogleFonts.tajawal(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: tx.isEarned ? const Color(0xFF16a34a) : AppColors.pink,
            ),
          ),
        ],
      ),
    );
  }
}
