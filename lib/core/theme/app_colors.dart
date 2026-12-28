import 'package:flutter/material.dart';

/// Centralized semantic & DESIGN.md color tokens for the GeoPlus mobile app.
abstract final class AppColors {
  // Primary Emerald accent
  static const Color emerald = Color(0xFF059669);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color emeraldDeep = Color(0xFF065F46);
  static const Color emeraldLight = Color(0xFFECFDF5);
  static const Color emeraldBorder = Color(0xFFA7F3D0);

  // Canvas, surfaces & borders
  static const Color canvas = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);
  static const Color sidebarDark = Color(0xFF0F172A);

  // Text hierarchy
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textHeading = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textSubtle = Color(0xFF94A3B8);

  // Semantic Danger (unified Red/Rose across all screens)
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerDark = Color(0xFF991B1B);
  static const Color dangerLight = Color(0xFFFEF2F2);
  static const Color dangerBorder = Color(0xFFFECACA);

  // Semantic Warning / Late / Half-Day / Pending
  static const Color amber = Color(0xFFD97706);
  static const Color amberDark = Color(0xFF92400E);
  static const Color amberBg = Color(0xFFFFFBEB);
  static const Color amberLight = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFFDE68A);

  // Semantic Info / Holiday / Trial
  static const Color info = Color(0xFF0284C7);
  static const Color infoDark = Color(0xFF0369A1);
  static const Color infoLight = Color(0xFFF0F9FF);
  static const Color infoBorder = Color(0xFFBAE6FD);

  // Semantic Leave (Purple)
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleLight = Color(0xFFF5F3FF);
  static const Color purpleBorder = Color(0xFFDDD6FE);
}
