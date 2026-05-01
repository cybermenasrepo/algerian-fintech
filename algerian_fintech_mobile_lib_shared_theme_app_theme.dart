import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/rural_theme.dart';

abstract class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: RC.bg,
        // DM Sans — clear, modern, good at large sizes
        textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme)
            .apply(bodyColor: RC.textPrimary, displayColor: RC.textPrimary),
        colorScheme: const ColorScheme.dark(
          primary: RC.green,
          secondary: RC.green,
          surface: RC.surface,
          error: RC.red,
          onPrimary: Colors.black,
          onSurface: RC.textPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: RC.bg,
          elevation: 0,
          scrolledUnderElevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
          ),
          iconTheme: IconThemeData(color: RC.textPrimary, size: 24),
          titleTextStyle: TextStyle(
            fontSize: 18, fontWeight: FontWeight.w600, color: RC.textPrimary,
          ),
        ),
        // Large buttons — easy to tap on cheap touchscreens
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: RC.green,
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, kBigTouchTarget),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kButtonRadius)),
            elevation: 0,
            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: RC.textPrimary,
            minimumSize: const Size(double.infinity, kBigTouchTarget),
            side: const BorderSide(color: RC.border2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kButtonRadius)),
            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: RC.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: RC.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: RC.greenBorder, width: 2),
          ),
          hintStyle: RT.body.copyWith(color: RC.textDim),
          // Larger label text for readability
          labelStyle: RT.label,
          errorStyle: RT.label.copyWith(color: RC.red),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: RC.elevated,
          contentTextStyle: RT.body,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),
        dividerTheme: const DividerThemeData(color: RC.border, thickness: 1, space: 0),
      );
}
