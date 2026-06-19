import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF131936);
  static const Color lime = Color(0xFFCCDB1E);
  static const Color pink = Color(0xFFCE3375);
  static const Color cream = Color(0xFFF4F5F0);
  static const Color white = Color(0xFFFFFFFF);
  static const Color navy2 = Color(0xFF1C2548);
  static const Color navy3 = Color(0xFF242D5A);

  static const Color textGrey = Color(0xFF889099);
  static const Color success = Color(0xFF16a34a);
  static const Color warning = Color(0xFFf59e0b);

  static const LinearGradient navyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [navy, navy2],
  );

  static const LinearGradient navyGradient2 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navy3],
  );

  static const BoxShadow cardShadow = BoxShadow(
    color: Color(0x20131936),
    blurRadius: 28,
    offset: Offset(0, 6),
  );

  static const BoxShadow lightShadow = BoxShadow(
    color: Color(0x10131936),
    blurRadius: 16,
    offset: Offset(0, 4),
  );

  static const BoxShadow strongShadow = BoxShadow(
    color: Color(0x30131936),
    blurRadius: 40,
    offset: Offset(0, 12),
  );
}
