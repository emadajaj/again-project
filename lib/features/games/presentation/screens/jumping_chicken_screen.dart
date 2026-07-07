import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/models/game_model.dart';
import '../../../../shared/providers/ticket_provider.dart';

class JumpingChickenScreen extends ConsumerStatefulWidget {
  final GameModel game;
  const JumpingChickenScreen({super.key, required this.game});

  @override
  ConsumerState<JumpingChickenScreen> createState() =>
      _JumpingChickenScreenState();
}

class _JumpingChickenScreenState extends ConsumerState<JumpingChickenScreen> {
  InAppWebViewController? _webCtrl;

  // ── معالجة الرسائل الواردة من JS ──────────────────────────────────
  void _onMessageFromJS(String message) {
    try {
      final Map<String, dynamic> data = jsonDecode(message);
      final type = data['type'] as String?;

      if (type == 'spendTicket') {
        // الـ JS يطلب خصم تيكت
        final amount = (data['amount'] as num?)?.toInt() ?? 1;
        final ok = ref.read(ticketProvider.notifier)
            .spendTickets(amount, widget.game.nameAr);
        // أعد النتيجة للـ JS
        _webCtrl?.evaluateJavascript(
          source: 'window.onTicketResult($ok);',
        );
        if (!ok) {
          _showSnack('رصيد التيكتات غير كافٍ! 🎟️');
        }
      } else if (type == 'gameResult') {
        // اللعبة انتهت — يمكن إضافة منطق مستقبلاً
        final win = data['win'] as bool? ?? false;
        if (win) {
          _showSnack('🎉 فزت! أحسنت يا بطل');
        }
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
    // نعرض الرصيد الحالي في شريط العنوان عبر Riverpod
    ref.watch(ticketProvider);

    return InAppWebView(
      initialData: InAppWebViewInitialData(
        data: _loadHtmlAsset(),
        mimeType: 'text/html',
        encoding: 'utf-8',
        baseUrl: WebUri('file:///android_asset/flutter_assets/assets/games/'),
      ),
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        transparentBackground: true,
        disableVerticalScroll: true,
        disableHorizontalScroll: true,
        supportZoom: false,
        mediaPlaybackRequiresUserGesture: false,
        useOnLoadResource: false,
      ),
      onWebViewCreated: (ctrl) {
        _webCtrl = ctrl;

        // ── JavascriptChannel: Flutter يستمع لرسائل JS ──
        ctrl.addJavaScriptHandler(
          handlerName: 'AgainBridge',
          callback: (args) {
            if (args.isNotEmpty) {
              _onMessageFromJS(args.first.toString());
            }
          },
        );
      },
      onLoadStop: (ctrl, url) {
        // حقن bridge بعد تحميل الصفحة ليعمل window.AgainBridge.postMessage
        ctrl.evaluateJavascript(source: '''
          window.AgainBridge = {
            postMessage: function(msg) {
              window.flutter_inappwebview.callHandler('AgainBridge', msg);
            }
          };
        ''');
      },
    );
  }

  // نقرأ HTML من assets بشكل مزامن عبر rootBundle
  // (InAppWebView يقبل HTML string مباشرة)
  String _loadHtmlAsset() {
    // نُعيد string فارغ مؤقتاً — الـ FutureBuilder في الـ parent يحمل الملف
    return '';
  }
}

/// ─── Wrapper يحمّل HTML من assets ثم يمرره للـ WebView ───────────────────
class JumpingChickenScreenWrapper extends ConsumerStatefulWidget {
  final GameModel game;
  const JumpingChickenScreenWrapper({super.key, required this.game});

  @override
  ConsumerState<JumpingChickenScreenWrapper> createState() =>
      _JumpingChickenScreenWrapperState();
}

class _JumpingChickenScreenWrapperState
    extends ConsumerState<JumpingChickenScreenWrapper> {
  InAppWebViewController? _webCtrl;
  String? _htmlContent;

  @override
  void initState() {
    super.initState();
    _loadHtml();
  }

  Future<void> _loadHtml() async {
    final data = await DefaultAssetBundle.of(context)
        .loadString('assets/games/jumping_chicken.html');
    if (mounted) setState(() => _htmlContent = data);
  }

  void _onMessageFromJS(String message) {
    try {
      final Map<String, dynamic> data = jsonDecode(message);
      final type = data['type'] as String?;

      if (type == 'spendTicket') {
        final amount = (data['amount'] as num?)?.toInt() ?? 1;
        final ok = ref
            .read(ticketProvider.notifier)
            .spendTickets(amount, widget.game.nameAr);
        _webCtrl?.evaluateJavascript(source: 'window.onTicketResult($ok);');
        if (!ok) _showSnack('رصيد التيكتات غير كافٍ! 🎟️');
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
        content: Text(text,
            style: GoogleFonts.tajawal(
                fontSize: 15, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center),
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // نراقب الرصيد — نُحدّث JS عند كل تغيير
    final ticketState = ref.watch(ticketProvider);

    // عند تغيير الرصيد: أخبر الـ HTML (اختياري — للعرض)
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
