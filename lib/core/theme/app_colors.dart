import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Standard Colors Wrapper to avoid direct Colors.* usage
  static const Color white = Colors.white;
  static const Color pureBlack = Colors.black;
  static const Color transparent = Colors.transparent;
  static const Color pureGrey = Colors.grey;
  static const Color blue = Colors.blue;
  static const Color orange = Colors.orange;
  static const Color red = Colors.red;
  static const Color pink = Colors.pink;
  static const Color purple = Colors.purple;
  static const Color teal = Colors.teal;
  static const Color amber = Colors.amber;
  static const Color brown = Colors.brown;

  // Brand Colors
  static const Color brandPurple = Color(0xFF7C3AED);
  static const Color brandIndigo = Color(0xFF6366F1);
  static const Color brandOrange = Color(0xFFF59E0B);
  static const Color brandAmber = Color(0xFFD97706);
  static const Color brandRed = Color(0xFFDC2626);

  // Primary Colors
  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue700 = Color(0xFF1D4ED8);
  static const Color blue900 = Color(0xFF1E3A8A);

  // Slate / Neutral Colors (Highly refined for light/dark dynamic UI)
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  // Legacy Neutral Colors (kept for compatibility with wizard screen)
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray900 = Color(0xFF111827);

  // Semantic Colors (Light Theme)
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Semantic Colors (Dark Theme equivalents)
  static const Color successBgDark = Color(0xFF064E3B);
  static const Color successTextDark = Color(0xFF6EE7B7);
  static const Color warningBgDark = Color(0xFF451A03);
  static const Color warningTextDark = Color(0xFFFDBA74);
  static const Color errorBgDark = Color(0xFF450A0A);
  static const Color errorTextDark = Color(0xFFFCA5A5);
  static const Color infoBgDark = Color(0xFF172554);
  static const Color infoTextDark = Color(0xFF93C5FD);

  // Status Banner Colors
  static const Color pendingBgDark = Color(0xFF3B2E1D);
  static const Color pendingBorderDark = Color(0xFFD97706);
  static const Color pendingTextDark = Color(0xFFFBBF24);
  static const Color pendingBgLight = Color(0xFFFFFBEB);
  static const Color pendingBorderLight = Color(0xFFFDE68A);
  static const Color pendingTextLight = Color(0xFFB45309);

  static const Color rejectedBgDark = Color(0xFF3B1E1E);
  static const Color rejectedBorderDark = Color(0xFFDC2626);
  static const Color rejectedTextDark = Color(0xFFF87171);
  static const Color rejectedBgLight = Color(0xFFFEF2F2);
  static const Color rejectedBorderLight = Color(0xFFFEE2E2);
  static const Color rejectedTextLight = Color(0xFFB91C1C);

  static const Color unverifiedBgDark = Color(0xFF1E293B);
  static const Color unverifiedBorderDark = Color(0xFF334155);
  static const Color unverifiedTextDark = Color(0xFF94A3B8);
  static const Color unverifiedBgLight = Color(0xFFF1F5F9);
  static const Color unverifiedBorderLight = Color(0xFFE2E8F0);
  static const Color unverifiedTextLight = Color(0xFF475569);

  // Disclaimer Card Colors
  static const Color disclaimerBgDark = Color(0xFF1E1B10);
  static const Color disclaimerBgLight = Color(0xFFFFFDF5);
  static const Color disclaimerBorderDark = Color(0xFF452203);
  static const Color disclaimerBorderLight = Color(0xFFFDE047);
  static const Color disclaimerIcon = Color(0xFFD97706);
  static const Color disclaimerTextDark = Color(0xFFFDE047);
  static const Color disclaimerTextLight = Color(0xFFB45309);

  static const Color primary = blue600;
  static const Color secondary = blue700;
  static const Color lightGrey = gray100;
  static const Color grey = gray600;
  static const Color black = gray900;
}