import 'package:flutter/material.dart';

// ── Colors ────────────────────────────────────────────────────────────────────
// High contrast palette — readable in direct sunlight on cheap screens

abstract class RC {
  // Backgrounds
  static const bg       = Color(0xFF07101E);   // App background
  static const surface  = Color(0xFF0D1929);   // Cards
  static const elevated = Color(0xFF142336);   // Balance card

  // Brand
  static const green       = Color(0xFF00D97E);
  static const greenDim    = Color(0x1A00D97E);
  static const greenBorder = Color(0x3800D97E);

  // Semantic
  static const red    = Color(0xFFFF3D5A);
  static const redDim = Color(0x1AFF3D5A);
  static const gold   = Color(0xFFFFC200);

  // Text — higher contrast than before
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecond  = Color(0xFF9AA5B4); // bumped up from 0xFF7A8799
  static const textDim     = Color(0xFF3D4F62);

  // Borders
  static const border  = Color(0x14FFFFFF);
  static const border2 = Color(0x24FFFFFF);
}

// ── Typography — LARGER than standard for rural users ────────────────────────
abstract class RT {
  // All sizes bumped +2–4px from the original theme
  static const TextStyle display = TextStyle(
    fontSize: 36, fontWeight: FontWeight.w700,
    color: RC.textPrimary, letterSpacing: -0.5,
  );
  static const TextStyle headingXL = TextStyle(
    fontSize: 24, fontWeight: FontWeight.w700, color: RC.textPrimary,
  );
  static const TextStyle headingLg = TextStyle(
    fontSize: 20, fontWeight: FontWeight.w600, color: RC.textPrimary,
  );
  static const TextStyle headingMd = TextStyle(
    fontSize: 18, fontWeight: FontWeight.w600, color: RC.textPrimary,
  );
  static const TextStyle body = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w400, color: RC.textPrimary,
  );
  static const TextStyle bodySm = TextStyle(
    fontSize: 15, fontWeight: FontWeight.w400, color: RC.textSecond,
  );
  static const TextStyle label = TextStyle(
    fontSize: 13, fontWeight: FontWeight.w600,
    color: RC.textSecond, letterSpacing: 0.4,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400, color: RC.textSecond,
  );
  static const TextStyle amount = TextStyle(
    fontSize: 40, fontWeight: FontWeight.w700,
    color: RC.textPrimary, letterSpacing: -1,
  );
}

// ── Touch targets — minimum 56dp (WCAG AAA) ──────────────────────────────────
const double kMinTouchTarget = 56.0;
const double kBigTouchTarget = 64.0;
const double kCardRadius     = 18.0;
const double kButtonRadius   = 16.0;
const double kChipRadius     = 12.0;
