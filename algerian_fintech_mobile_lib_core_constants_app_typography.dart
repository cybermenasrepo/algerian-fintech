import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract class AppTypography {
  static TextStyle get _base => GoogleFonts.dmSans(color: AppColors.textPrimary);

  // ── Display ──────────────────────────────────────────────
  static TextStyle get displayLg => _base.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      );

  static TextStyle get displayMd => _base.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      );

  // ── Heading ──────────────────────────────────────────────
  static TextStyle get headingLg => _base.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get headingMd => _base.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get headingSm => _base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      );

  // ── Body ─────────────────────────────────────────────────
  static TextStyle get bodyLg => _base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get bodyMd => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
      );

  static TextStyle get bodySm => _base.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecond,
      );

  // ── Label / Caption ──────────────────────────────────────
  static TextStyle get label => _base.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: AppColors.textSecond,
      );

  static TextStyle get caption => _base.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecond,
      );

  // ── Numeric ──────────────────────────────────────────────
  static TextStyle get balanceLg => _base.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
      );

  static TextStyle get amountInput => _base.copyWith(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.0,
      );
}
