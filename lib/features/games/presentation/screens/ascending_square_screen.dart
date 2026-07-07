import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/models/game_model.dart';
import '../../../../shared/providers/ticket_provider.dart';

/// ─── Wrapper يحمّل HTML من assets ثم يمرره للـ WebView ───────────────────
class AscendingSquareScreenWrapper extends ConsumerStatefulWidget {
  final GameModel game;
  const AscendingSquareScreenWrapper({super.key, required this.game});

  @override
  ConsumerState<AscendingSquareScreenWrapper> createState() =>
      _AscendingSquareScreenWrapperState();
}

class _AscendingSquareScreenWrapperState
    extends ConsumerState<AscendingSquareScreenWrapper> {
  InAppWebViewController? _webCtrl;
  String? _htmlContent;

  @override
  void initState() {
    super.initState();
    _loadHtml();
  }

  Future<void> _loadHtml() async {
    final data = await DefaultAssetBundle.of(context)
        .loadString('assets/games/ascending_square.html');
    if (mounted) setState(() => _htmlContent = data);
  }

  void _onMessageFromJS(String message) {
    try {
      final Map<String, dynamic> data = jsonDecode(message);
      final type = data['type'] as String?;

      if (type == 'spendTicket') {
        // JS فعّل ticketArmed مباشرة — نخصم من Flutter في الخلفية
        // إذا فشل: نستدعي window.notifyNoTickets() لإلغاء التفعيل
        final amount = (data['amount'] as num?)?.toInt() ?? 1;
        final ok = ref
            .read(ticketProvider.notifier)
            .spendTickets(amount, widget.game.nameAr);
        if (!ok) {
          // رصيد غير كافٍ: أخبر JS ليُلغي ticketArmed ويعرض التنبيه
          _webCtrl?.evaluateJavascript(
              source: 'window.notifyNoTickets();');
          _showSnack('رصيد التيكتات غير كافٍ! 🎟️');
        }
        // عند النجاح: لا نرسل شيئاً — اللعبة سبق فعّلت ticketArmed
      } else if (type == 'cashout') {
        // اللاعب سحب نقاطه بأمان
        final score = (data['score'] as num?)?.toInt() ?? 0;
        if (score > 0) _showSnack('💰 أحسنت! سحبت $score نقطة بأمان');
      } else if (type == 'gameResult') {
        final win = data['win'] as bool? ?? false;
        if (win) _showSnack('🎉 فزت! أحسنت يا بطل');
      }
    } catch (_) {}
  }

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          text,
          style: GoogleFonts.tajawal(
              fontSize: 15, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center,
        ),
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // نراقب الرصيد — نُحدّث JS عند كل تغيير
    final ticketState = ref.watch(ticketProvider);

    // عند تغيير الرصيد: أخبر الـ HTML (اختياري)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _webCtrl?.evaluateJavascript(
        source:
            'if(typeof window.onFlutterTicketUpdate==="function") window.onFlutterTicketUpdate(${ticketState.balance});',
      );
    });

    if (_htmlContent == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.lime),
      );
    }

    return InAppWebView(
      initialData: InAppWebViewInitialData(
        data: _htmlContent!,
        mimeType: 'text/html',
        encoding: 'utf-8',
      ),
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        transparentBackground: true,
        disableVerticalScroll: false,
        disableHorizontalScroll: true,
        supportZoom: false,
        mediaPlaybackRequiresUserGesture: false,
      ),
      onWebViewCreated: (ctrl) {
        _webCtrl = ctrl;
        ctrl.addJavaScriptHandler(
          handlerName: 'AgainBridge',
          callback: (args) {
            if (args.isNotEmpty) _onMessageFromJS(args.first.toString());
          },
        );
      },
      onLoadStop: (ctrl, url) {
        // حقن bridge بعد التحميل
        ctrl.evaluateJavascript(source: '''
          window.AgainBridge = {
            postMessage: function(msg) {
              window.flutter_inappwebview.callHandler('AgainBridge', msg);
            }
          };
          // أرسل الرصيد الحالي للصفحة
          if(typeof window.onFlutterTicketUpdate === "function") {
            window.onFlutterTicketUpdate(${ticketState.balance});
          }
        ''');
      },
    );
  }
}
