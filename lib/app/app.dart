// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../app/router.dart';
// import '../app/theme.dart';

// class AgainApp extends ConsumerWidget {
//   const AgainApp({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final router = ref.watch(routerProvider);

//     return MaterialApp.router(
//       title: 'aGain',
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.lightTheme,
//       routerConfig: router,
//       locale: const Locale('ar', 'SY'),
//       supportedLocales: const [
//         Locale('ar', 'SY'),
//         Locale('en', 'US'),
//       ],
//       localizationsDelegates: const [
//         DefaultMaterialLocalizations.delegate,
//         DefaultWidgetsLocalizations.delegate,
//       ],
//       builder: (context, child) {
//         return Directionality(
//           textDirection: TextDirection.rtl,
//           child: child ?? const SizedBox.shrink(),
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // ⬅️ تأكد من وجود هذا الاستيراد للترجمات
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app/router.dart';
import '../app/theme.dart';

class AgainApp extends ConsumerWidget {
  const AgainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'aGain',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,

      // إعدادات اللغة العربية لتعمل بشكل كامل ومستقر
      locale: const Locale('ar', 'SY'),
      supportedLocales: const [
        Locale('ar', 'SY'),
        Locale('en', 'US'),
      ],

      // ⚠️ التعديل الجوهري هنا: إضافة الـ Delegates الشاملة لكل العناصر والمكتبات
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate, // مهمة جداً لبعض العناصر المدمجة
      ],

      // تعديل الـ builder ليمرر الـ context والنصوص المترجمة بشكل سليم دون كسر الشجرة
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.of(context).textScaler,
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
