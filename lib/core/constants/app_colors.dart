import 'package:flutter/material.dart';

/// Centralized Design Tokens for UVA Admin App
/// All colors, gradients, and shadows should be referenced from this single file.
class AppColors {
  AppColors._();

  // ==========================================
  // BRAND & ACCENT TOKENS
  // ==========================================
  static const Color primary = Color(0xFF4F46E5); // Modern Indigo
  static const Color primaryDark = Color(0xFF3730A3); // Deep Indigo
  static const Color primaryLight = Color(0xFF818CF8); // Soft Indigo
  static const Color primarySubtle = Color(0xFFEEF2FF); // Indigo 50 (tint)
  
  static const Color accent = Color(0xFF06B6D4); // Vibrant Cyan
  static const Color accentDark = Color(0xFF0891B2); // Cyan 600
  static const Color accentSubtle = Color(0xFFECFEFF); // Cyan 50

  // ==========================================
  // SURFACES & BACKGROUNDS (LIGHT THEME)
  // ==========================================
  static const Color background = Color(0xFFF8FAFC); // Slate 50 (App canvas)
  static const Color surface = Color(0xFFFFFFFF); // Pure White surface
  static const Color surfaceSubtle = Color(0xFFF1F5F9); // Slate 100 (Inputs/Sections)
  static const Color card = Color(0xFFFFFFFF); // Card background
  
  static const Color border = Color(0xFFE2E8F0); // Slate 200 (Default border)
  static const Color borderSubtle = Color(0xFFF1F5F9); // Slate 100
  static const Color borderFocused = Color(0xFF4F46E5); // Active border
  static const Color divider = Color(0xFFE2E8F0);

  // ==========================================
  // TYPOGRAPHY & CONTENT TOKENS
  // ==========================================
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900 (High contrast)
  static const Color textSecondary = Color(0xFF475569); // Slate 600 (Medium contrast)
  static const Color textTertiary = Color(0xFF94A3B8); // Slate 400 (Subtle/hints)
  static const Color textMuted = Color(0xFFCBD5E1); // Slate 300 (Disabled)
  static const Color textOnPrimary = Color(0xFFFFFFFF); // White on colored buttons

  // ==========================================
  // STATUS & FEEDBACK TOKENS
  // ==========================================
  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color successBg = Color(0xFFECFDF5); // Emerald 50
  static const Color successBorder = Color(0xFFA7F3D0); // Emerald 200

  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color warningBg = Color(0xFFFFFBEB); // Amber 50
  static const Color warningBorder = Color(0xFFFDE68A); // Amber 200

  static const Color error = Color(0xFFEF4444); // Red 500
  static const Color errorBg = Color(0xFFFEF2F2); // Red 50
  static const Color errorBorder = Color(0xFFFECACA); // Red 200

  static const Color info = Color(0xFF3B82F6); // Blue 500
  static const Color infoBg = Color(0xFFEFF6FF); // Blue 50
  static const Color infoBorder = Color(0xFFBFDBFE); // Blue 200

  // ==========================================
  // GRADIENTS
  // ==========================================
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [primaryDark, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient brandGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ==========================================
  // SHADOWS
  // ==========================================
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x080F172A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> subtleShadow = [
    BoxShadow(
      color: Color(0x05000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: Color(0x334F46E5),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  // ==========================================
  // BACKWARDS COMPATIBILITY ALIASES
  // (Prevents breaking any legacy references)
  // ==========================================
  static const Color backgroundLight = background;
  static const Color surfaceLight = surface;
  static const Color cardLight = card;
  static const Color borderLight = border;
  static const Color textPrimaryLight = textPrimary;
  static const Color textSecondaryLight = textSecondary;

  // Dark aliases mapped to light tokens so dark references gracefully use light theme
  static const Color backgroundDark = background;
  static const Color surfaceDark = surface;
  static const Color cardDark = card;
  static const Color borderDark = border;
  static const Color textPrimaryDark = textPrimary;
  static const Color textSecondaryDark = textSecondary;
}

