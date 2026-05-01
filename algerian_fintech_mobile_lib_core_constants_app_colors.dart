import 'package:flutter/material.dart';

abstract class AppColors {
  // ── Brand ──────────────────────────────────────────────
  static const Color green       = Color(0xFF00D97E);
  static const Color greenDim    = Color(0x1A00D97E); // 10%
  static const Color greenBorder = Color(0x3800D97E); // 22%
  static const Color greenGlow   = Color(0x4D00D97E); // 30%

  // ── Semantic ────────────────────────────────────────────
  static const Color red         = Color(0xFFFF3D5A);
  static const Color redDim      = Color(0x1AFF3D5A);
  static const Color redBorder   = Color(0x2EFF3D5A);

  static const Color gold        = Color(0xFFFFC200);
  static const Color goldDim     = Color(0x1AFFC200);
  static const Color goldBorder  = Color(0x33FFC200);

  static const Color blue        = Color(0xFF3B82F6);
  static const Color blueDim     = Color(0x1A3B82F6);

  static const Color purple      = Color(0xFFA855F7);
  static const Color purpleDim   = Color(0x1AA855F7);

  // ── Backgrounds ─────────────────────────────────────────
  static const Color bg          = Color(0xFF07101E); // App background
  static const Color surface1    = Color(0xFF0D1929); // Cards, sheets
  static const Color surface2    = Color(0xFF142336); // Elevated (balance card)

  // ── Text ────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecond  = Color(0xFF7A8799); // Labels, subtitles
  static const Color textDim     = Color(0xFF28394D); // Placeholders, disabled

  // ── Borders ─────────────────────────────────────────────
  static const Color border      = Color(0x12FFFFFF); // 7% white
  static const Color border2     = Color(0x21FFFFFF); // 13% white

  // ── Service icon backgrounds (for bill categories) ───────
  static const Color electricBg  = Color(0x1AFF9800);
  static const Color waterBg     = Color(0x1A3B82F6);
  static const Color taxBg       = Color(0x1A10B981);
  static const Color mobileBg    = Color(0x1AEC4899);
  static const Color fineBg      = Color(0x1AEF4444);
  static const Color carBg       = Color(0x1A6366F1);
}
