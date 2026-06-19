import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get display => GoogleFonts.fredoka(
        fontSize: 32,
        color: AppColors.navy,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get h1 => GoogleFonts.fredoka(
        fontSize: 24,
        color: AppColors.navy,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get h2 => GoogleFonts.fredoka(
        fontSize: 20,
        color: AppColors.navy,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get h3 => GoogleFonts.tajawal(
        fontSize: 18,
        color: AppColors.navy,
        fontWeight: FontWeight.w700,
      );

  static TextStyle get body => GoogleFonts.tajawal(
        fontSize: 16,
        color: AppColors.navy,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get bodyBold => GoogleFonts.tajawal(
        fontSize: 16,
        color: AppColors.navy,
        fontWeight: FontWeight.w700,
      );

  static TextStyle get caption => GoogleFonts.tajawal(
        fontSize: 12,
        color: AppColors.textGrey,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get captionBold => GoogleFonts.tajawal(
        fontSize: 12,
        color: AppColors.navy,
        fontWeight: FontWeight.w700,
      );

  static TextStyle get small => GoogleFonts.tajawal(
        fontSize: 11,
        color: AppColors.textGrey,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get button => GoogleFonts.tajawal(
        fontSize: 16,
        color: AppColors.navy,
        fontWeight: FontWeight.w900,
      );

  static TextStyle get displayWhite => display.copyWith(color: AppColors.white);
  static TextStyle get h1White => h1.copyWith(color: AppColors.white);
  static TextStyle get h2White => h2.copyWith(color: AppColors.white);
  static TextStyle get bodyWhite => body.copyWith(color: AppColors.white);
  static TextStyle get captionWhite => caption.copyWith(color: AppColors.white);
  static TextStyle get h1Lime => h1.copyWith(color: AppColors.lime);
  static TextStyle get h2Lime => h2.copyWith(color: AppColors.lime);
  static TextStyle get bodyLime => body.copyWith(color: AppColors.lime);
  static TextStyle get captionLime => caption.copyWith(color: AppColors.lime);
  static TextStyle get bodyPink => body.copyWith(color: AppColors.pink);
  static TextStyle get captionPink => caption.copyWith(color: AppColors.pink);
}
